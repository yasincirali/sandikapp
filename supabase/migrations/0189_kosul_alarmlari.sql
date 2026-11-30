-- 0189 — Koşul alarmı: "THY'de RSI 30'un altına inerse" ve "kendi Pine
-- göstergemin koşulu oluşursa haber ver" (yasin 2026-11-30)
--
-- ## İstek
-- yasin 2026-11-30: "Her varlık için göstergeler (kendi pine kodu dahil) ile
-- kendine bildirim attırabilmeli." 0170 gösterge alarmı yalnız fiyatın sabit
-- bir seviyeyi (EMA/MA/Bollinger) kesmesini izliyordu; osilatör eşiği (RSI,
-- Stochastic, Williams %R, CCI), MACD/EMA kesişimi ve kullanıcının kendi
-- göstergesi bildirim üretemiyordu.
--
-- ## Karar: AYRI tablo (0169/0170 ile aynı gerekçe)
-- `gosterge_alarmlari` kolon kümesi (tek `gosterge` kodu, fiyat karşısında
-- seviye) bu şekle uymaz; eski build satırı okuyup uydurma bir EMA gibi
-- gösterirdi. Yeni tabloyu eski istemci hiç görmez (CLAUDE.md "sunucu eski
-- sürümlerle uyumlu": yalnız EKLER). Tablo, tetikleyiciler, bir CHECK
-- genişletmesi ve iki fonksiyonun `create or replace`'i; kolon/RPC kaldırılmaz.
--
-- ## Hesap: tek motor
-- Değer ve seviye `_shared/kosul_motoru.js` ile hesaplanır (Dart motorunun
-- `dart compile js` çıktısı): uygulamadaki önizleme ile sunucu AYNI kodu
-- çalıştırır. Pine kodu sunucuda yorumlanır; `kullanici_gostergeleri.kod`
-- (0141) service role ile okunur, satır yalnız `gosterge_id` tutar ki kullanıcı
-- kodu düzenleyince alarm de yeni kodla çalışsın.
--
-- ## Tetikleme: TARAF DEĞİŞİMİ (0170 ile aynı kural)
-- Her ölçüm (değer, seviye) çiftidir; değer seviyenin üstündeyse 'ust', altında
-- 'alt'. `son_taraf` null iken ilk tur yalnız yazar. `tekrar=false` → tek atış
-- (çalınca enabled=false + triggered_at). `tekrar=true` → çalınca enabled
-- KALIR, triggered_at ve tetik_* her çalışta güncellenir, son_taraf yeni tarafa
-- geçer; çift push koşullu UPDATE ile (son_taraf okunduğu gibiyse yaz) önlenir.
-- Tekrarlı satır aynı TR gününde en fazla 1 kez çalar (sunucu turu).
--
-- ## İzin kuralı (yasin onayı)
--   * Ücretsiz: yalnız 1 satır, kaynak='yerlesik' ve gosterge in ('rsi','macd').
--   * Premium (`premium_icerik_gorebilir()`, 0116): sınırsız yerleşik + en
--     fazla 20 Pine alarmı.
--   * Herkes: toplam en fazla 100 satır (kötüye kullanıma karşı kaba sınır).
-- Politikalar "kendi satırı ve (Premium ya da ücretsiz kümede)" der; sayı
-- sınırları RLS ile ifade edilemediği için tetikleyicide. Hata mesajında sabit
-- işaret: 'kosul_siniri' (ücretsizde 1 dolu), 'pine_siniri' (20 dolu); istemci
-- mesajda arar, ham metin kullanıcıya gitmez. Okuma ve silme her zaman sahibine
-- açık (aboneliği biten alarmını görür, siler). Premium'u biten kullanıcının
-- Premium gerektiren satırını sunucu DEĞERLENDİRMEZ (alarm turu), silmez.
--
-- ## Ücretsiz 20 alarm tavanı (0181)
-- Koşul alarmı da aynı toplam tavana girer: `alarm_satiri_aktif`e
-- 'kosul_alarmlari' dalı (aktif = enabled and (tekrar or triggered_at null),
-- price_alerts ile aynı) eklenir ve `alarm_tavani_denetim` beşinci tabloyu
-- sayar. Fonksiyonlar 0181'den BİREBİR + yeni dal; kapılar değişmez.
--
-- ## Çan kaydı
-- `app_notifications.type` CHECK'ine 'kosul_alarm' eklenir (0188 listesi +
-- bir tür; hiçbiri çıkmaz). Eski build bilinmeyen türü genel satır gösterir.
--
-- ## Kişisel veri
-- Kullanıcının kendi kurduğu alarm (sembol, gösterge, eşik). Fiyat alarmıyla
-- aynı amaç ve saklama (hesap silinene kadar, `on delete cascade`), üçüncü
-- tarafa gitmez. Yasal metne dokunulmaz (0169/0170 ile aynı).
--
-- ## Sunucu
-- Yalnız Frankfurt. Cron yok: değerlendirme var olan `check-price-alerts` /
-- `-hizli` işinde (kendi try bloğunda).

-- ── 1) Tablo ────────────────────────────────────────────────────────────────
create table if not exists public.kosul_alarmlari (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null default auth.uid()
                  references auth.users(id) on delete cascade,
  symbol          text not null check (char_length(symbol) between 1 and 40),
  label           text not null check (char_length(btrim(label)) between 1 and 80),
  kaynak          text not null check (kaynak in ('yerlesik', 'pine')),
  -- Yerleşik göstergenin kodu (Dart `YerlesikKosul`); Pine satırında null.
  gosterge        text check (gosterge in
                    ('rsi', 'macd', 'stochastic', 'williams_r', 'cci', 'ema_kesisim')),
  parametreler    jsonb not null default '{}'
                  check (jsonb_typeof(parametreler) = 'object'),
  -- Pine satırının kodu burada tutulur; silinirse alarm de gider.
  gosterge_id     uuid references public.kullanici_gostergeleri(id) on delete cascade,
  -- İzlenen çizgi (plot adı) ya da 'alertcondition:<başlık>'.
  cizgi           text not null check (char_length(cizgi) between 1 and 120),
  karsi           text not null check (karsi in ('esik', 'fiyat', 'cizgi')),
  karsi_cizgi     text check (char_length(karsi_cizgi) <= 120),
  esik            numeric(24, 8),
  yon             text not null check (yon in ('yukari', 'asagi', 'her_ikisi')),
  tekrar          boolean not null default false,
  son_taraf       text check (son_taraf in ('ust', 'alt')),
  -- Sunucunun karşılaştırdığı son sayılar (listede "RSI 28,4" yazmak için).
  son_deger       numeric(24, 8),
  son_seviye      numeric(24, 8),
  son_degerlendirme timestamptz,
  enabled         boolean not null default true,
  triggered_at    timestamptz,
  tetik_deger     numeric(24, 8),
  tetik_seviye    numeric(24, 8),
  tetik_fiyat     numeric(24, 8),
  created_at      timestamptz not null default now(),
  constraint kosul_alarmlari_pine_gosterge
    check (kaynak <> 'pine' or gosterge_id is not null),
  constraint kosul_alarmlari_yerlesik_gosterge
    check (kaynak <> 'yerlesik' or gosterge is not null),
  constraint kosul_alarmlari_esik_var
    check (karsi <> 'esik' or esik is not null),
  constraint kosul_alarmlari_karsi_cizgi_var
    check (karsi <> 'cizgi' or karsi_cizgi is not null)
);

create index if not exists ix_kosul_alarmlari_active
  on public.kosul_alarmlari (symbol)
  where enabled;

create index if not exists ix_kosul_alarmlari_user
  on public.kosul_alarmlari (user_id, created_at desc);

alter table public.kosul_alarmlari enable row level security;
alter table public.kosul_alarmlari force row level security;

drop policy if exists kosul_alarmlari_own_select on public.kosul_alarmlari;
create policy kosul_alarmlari_own_select on public.kosul_alarmlari
  for select to authenticated using ((select auth.uid()) = user_id);

-- Yazma: Premium (kapı kapalıyken herkes) ya da ücretsiz kümedeki satır
-- (yerleşik RSI/MACD). Sayı sınırı tetikleyicide.
drop policy if exists kosul_alarmlari_own_insert on public.kosul_alarmlari;
create policy kosul_alarmlari_own_insert on public.kosul_alarmlari
  for insert to authenticated
  with check ((select auth.uid()) = user_id
              and (public.premium_icerik_gorebilir()
                   or (kaynak = 'yerlesik' and gosterge in ('rsi', 'macd'))));

drop policy if exists kosul_alarmlari_own_update on public.kosul_alarmlari;
create policy kosul_alarmlari_own_update on public.kosul_alarmlari
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id
              and (public.premium_icerik_gorebilir()
                   or (kaynak = 'yerlesik' and gosterge in ('rsi', 'macd'))));

drop policy if exists kosul_alarmlari_own_delete on public.kosul_alarmlari;
create policy kosul_alarmlari_own_delete on public.kosul_alarmlari
  for delete to authenticated using ((select auth.uid()) = user_id);

-- Açık GRANT (0161 sonrası kural): istemci kendi satırını CRUD eder, sunucu
-- (check-price-alerts) okur ve damgalar. anon hiçbir şey göremez.
revoke all on table public.kosul_alarmlari from public, anon, authenticated;
grant select, insert, update, delete on table public.kosul_alarmlari to authenticated;
grant select, insert, update, delete on table public.kosul_alarmlari to service_role;

-- ── 2) Denetim tetikleyicisi ────────────────────────────────────────────────
-- SECURITY INVOKER: sayım çağıranın RLS'i altında yalnız kendi satırlarını
-- görür (0170 deseni). service_role (oturumsuz) yalnız 100 sınırına tabi;
-- Premium sınırları kullanıcı yazmalarına uygulanır.
create or replace function public.kosul_alarmlari_denetim()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if tg_op = 'INSERT' then
    -- Aynı kullanıcının iki eşzamanlı yazması sınırı birlikte aşmasın.
    perform pg_advisory_xact_lock(
      hashtextextended('kosul_alarmlari:' || new.user_id::text, 0));
    if (select count(*) from public.kosul_alarmlari k
         where k.user_id = new.user_id) >= 100 then
      raise exception 'kosul_alarmlari: en fazla 100 alarm'
        using errcode = 'P0001';
    end if;
  end if;

  -- Pine satırı kullanıcının KENDİ göstergesine bağlanır (RLS yalnız satırın
  -- sahibini denetler; başkasının gosterge_id'si FK'den geçerdi).
  if new.kaynak = 'pine' and not exists (
       select 1 from public.kullanici_gostergeleri g
        where g.id = new.gosterge_id and g.user_id = new.user_id) then
    raise exception 'kosul_alarmlari: gosterge bulunamadi'
      using errcode = 'P0001';
  end if;

  if v_uid is not null and not public.premium_icerik_gorebilir() then
    -- Ücretsiz: yalnız 1 satır (RLS zaten yalnız yerleşik RSI/MACD'ye izin
    -- verir; Premium'u bitmiş kullanıcının artık satırları da sayılır).
    if tg_op = 'INSERT'
       and exists (select 1 from public.kosul_alarmlari k
                    where k.user_id = new.user_id) then
      raise exception 'kosul_siniri: ucretsiz planda en fazla 1 kosul alarmi'
        using errcode = '54000', hint = 'kosul_siniri';
    end if;
  end if;

  if new.kaynak = 'pine'
     and (tg_op = 'INSERT' or old.kaynak is distinct from 'pine') then
    perform pg_advisory_xact_lock(
      hashtextextended('kosul_alarmlari:' || new.user_id::text, 0));
    if (select count(*) from public.kosul_alarmlari k
         where k.user_id = new.user_id and k.kaynak = 'pine'
           and k.id is distinct from new.id) >= 20 then
      raise exception 'pine_siniri: en fazla 20 pine alarmi'
        using errcode = '54000', hint = 'pine_siniri';
    end if;
  end if;

  if tg_op = 'UPDATE' then
    new.user_id := old.user_id;
    new.created_at := old.created_at;
    -- Tanım değişti: eski taraf/ölçüm başka bir koşula aitti; yeniden "ilk
    -- değerlendirme" gibi davranılır (uydurma kesişim yok, 0170 ile aynı).
    if (new.symbol, new.gosterge, new.parametreler, new.gosterge_id, new.cizgi,
        new.karsi, new.karsi_cizgi, new.esik, new.yon)
       is distinct from
       (old.symbol, old.gosterge, old.parametreler, old.gosterge_id, old.cizgi,
        old.karsi, old.karsi_cizgi, old.esik, old.yon) then
      new.son_taraf := null;
      new.son_deger := null;
      new.son_seviye := null;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists kosul_alarmlari_denetim on public.kosul_alarmlari;
create trigger kosul_alarmlari_denetim
  before insert or update on public.kosul_alarmlari
  for each row execute function public.kosul_alarmlari_denetim();

-- ── 3) Çan kaydı türü ───────────────────────────────────────────────────────
alter table public.app_notifications
  drop constraint if exists app_notifications_type_check;
alter table public.app_notifications
  add constraint app_notifications_type_check check (type in (
    'partner_invite', 'daily_brief', 'weekly_summary', 'monthly_summary',
    'watchlist_move', 'inflation_day', 'calendar_nudge', 'temettu',
    'yuzde_alarm', 'gosterge_alarm', 'cizim_alarm', 'saatli_bildirim',
    'kosul_alarm'));

-- ── 4) Ücretsiz alarm tavanı (0181) — beşinci tablo ─────────────────────────
-- 0181'deki tanım BİREBİR + 'kosul_alarmlari' dalı.
create or replace function public.alarm_satiri_aktif(p_tablo text, p_satir jsonb)
returns boolean
language sql
immutable
set search_path = public, pg_temp
as $$
  select case p_tablo
    when 'price_alerts' then
      coalesce((p_satir->>'enabled')::boolean, false)
      and (coalesce((p_satir->>'tekrar')::boolean, false)
           or p_satir->>'triggered_at' is null)
    when 'yuzde_alarmlari' then
      coalesce((p_satir->>'enabled')::boolean, false)
    when 'gosterge_alarmlari' then
      coalesce((p_satir->>'enabled')::boolean, false)
      and p_satir->>'triggered_at' is null
    when 'cizim_alarmlari' then
      coalesce((p_satir->>'enabled')::boolean, false)
      and p_satir->>'triggered_at' is null
    when 'kosul_alarmlari' then
      coalesce((p_satir->>'enabled')::boolean, false)
      and (coalesce((p_satir->>'tekrar')::boolean, false)
           or p_satir->>'triggered_at' is null)
    else false
  end;
$$;

revoke all on function public.alarm_satiri_aktif(text, jsonb) from public, anon, authenticated;

comment on function public.alarm_satiri_aktif(text, jsonb) is
  'Alarm satırı tavana sayılır mı (istemci isActive ile aynı; 0181, 0189).';

-- 0181 `alarm_tavani_denetim`: kapılar ve hata aynı; yalnız sayıma
-- kosul_alarmlari eklendi.
create or replace function public.alarm_tavani_denetim()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  -- RemoteConfigService `free_price_alert_limit` ile aynı (alarm_tavani_test).
  v_tavan constant integer := 20;
  v_uid uuid := (select auth.uid());
  v_kapi boolean;
  v_acil boolean;
  v_toplam integer;
begin
  -- Sunucu/cron yazmaları (service_role, oturumsuz) muaf.
  if v_uid is null then
    return new;
  end if;

  -- Yalnız bir alarmı AKTİF YAPAN yazma sayılır.
  if not public.alarm_satiri_aktif(tg_table_name, to_jsonb(new)) then
    return new;
  end if;
  if tg_op = 'UPDATE'
     and public.alarm_satiri_aktif(tg_table_name, to_jsonb(old)) then
    return new;
  end if;

  -- İstemcinin priceAlertLimitProvider kararı (0181 "Kural").
  select a.kapi_acik, a.acil_kapali
    into v_kapi, v_acil
    from public.premium_ayar a
   where a.tek;
  if not coalesce(v_kapi, false) or coalesce(v_acil, false) then
    return new;
  end if;
  if not exists (
    select 1
      from public.aktif_cihaz ac
      join public.kayitli_cihazlar k
        on k.user_id = ac.user_id and k.cihaz_id = ac.cihaz_id
     where ac.user_id = new.user_id
       and k.platform = 'ios'
  ) then
    return new;
  end if;
  if public.premium_mi_kullanici(new.user_id) then
    return new;
  end if;

  perform pg_advisory_xact_lock(
    hashtextextended('alarm_tavani:' || new.user_id::text, 0));

  select
      (select count(*) from public.price_alerts p
        where p.user_id = new.user_id and p.enabled
          and (p.tekrar or p.triggered_at is null))
    + (select count(*) from public.yuzde_alarmlari y
        where y.user_id = new.user_id and y.enabled)
    + (select count(*) from public.gosterge_alarmlari g
        where g.user_id = new.user_id and g.enabled and g.triggered_at is null)
    + (select count(*) from public.cizim_alarmlari c
        where c.user_id = new.user_id and c.enabled and c.triggered_at is null)
    + (select count(*) from public.kosul_alarmlari ko
        where ko.user_id = new.user_id and ko.enabled
          and (ko.tekrar or ko.triggered_at is null))
    into v_toplam;

  if v_toplam >= v_tavan then
    raise exception 'alarm_siniri: ucretsiz planda en fazla % aktif alarm', v_tavan
      using errcode = '54000',
            hint = 'alarm_siniri';
  end if;
  return new;
end;
$$;

revoke all on function public.alarm_tavani_denetim() from public, anon, authenticated;

comment on function public.alarm_tavani_denetim() is
  'Ücretsiz aktif alarm tavanı (20; beş tablo toplamı), istemci '
  'priceAlertLimitProvider ile aynı kapılar; service_role muaf (0181, 0189).';

drop trigger if exists alarm_tavani on public.kosul_alarmlari;
create trigger alarm_tavani
  before insert or update on public.kosul_alarmlari
  for each row execute function public.alarm_tavani_denetim();

-- ── Doğrulama ───────────────────────────────────────────────────────────────
do $$
begin
  if has_table_privilege('anon', 'public.kosul_alarmlari', 'SELECT')
     or has_table_privilege('anon', 'public.kosul_alarmlari', 'INSERT') then
    raise exception '0189: anon kosul_alarmlari tablosuna erisememeli';
  end if;
  if not (has_table_privilege('authenticated', 'public.kosul_alarmlari', 'SELECT')
      and has_table_privilege('authenticated', 'public.kosul_alarmlari', 'INSERT')
      and has_table_privilege('authenticated', 'public.kosul_alarmlari', 'UPDATE')
      and has_table_privilege('authenticated', 'public.kosul_alarmlari', 'DELETE')) then
    raise exception '0189: authenticated CRUD GRANT eksik';
  end if;
  if not (has_table_privilege('service_role', 'public.kosul_alarmlari', 'SELECT')
      and has_table_privilege('service_role', 'public.kosul_alarmlari', 'UPDATE')) then
    raise exception '0189: service_role okuma/damga GRANT eksik';
  end if;
  if not exists (select 1 from pg_class
                  where oid = 'public.kosul_alarmlari'::regclass
                    and relrowsecurity and relforcerowsecurity) then
    raise exception '0189: RLS (enable + force) kapali';
  end if;
  if (select count(*) from pg_policies
       where schemaname = 'public' and tablename = 'kosul_alarmlari') <> 4 then
    raise exception '0189: dort politika bekleniyordu';
  end if;
  if exists (select 1 from pg_policies
              where schemaname = 'public' and tablename = 'kosul_alarmlari'
                and not ('authenticated' = any(roles))) then
    raise exception '0189: politikalar yalniz authenticated icin olmali';
  end if;

  if not exists (
    select 1 from pg_proc p
     where p.oid = 'public.kosul_alarmlari_denetim()'::regprocedure
       and p.proconfig @> array['search_path=public, pg_temp']) then
    raise exception '0189: kosul_alarmlari_denetim search_path tasimali';
  end if;
  if not exists (
    select 1 from pg_proc p
     where p.oid = 'public.alarm_tavani_denetim()'::regprocedure
       and p.prosecdef
       and exists (select 1 from unnest(p.proconfig) c where c like 'search_path=%')) then
    raise exception '0189: alarm_tavani_denetim SECURITY DEFINER + search_path olmali';
  end if;
  if has_function_privilege('authenticated', 'public.alarm_tavani_denetim()', 'EXECUTE')
     or has_function_privilege('authenticated', 'public.alarm_satiri_aktif(text, jsonb)', 'EXECUTE') then
    raise exception '0189: alarm tavani fonksiyonlari istemciye acik olmamali';
  end if;

  if (select count(*) from pg_trigger t
       where t.tgrelid = 'public.kosul_alarmlari'::regclass
         and t.tgname in ('alarm_tavani', 'kosul_alarmlari_denetim')
         and not t.tgisinternal and t.tgenabled <> 'D') <> 2 then
    raise exception '0189: kosul_alarmlari tetikleyicileri eksik';
  end if;

  -- 0181'in "aktif" tanımı bozulmadı + yeni dal.
  if not public.alarm_satiri_aktif('price_alerts', '{"enabled":true,"triggered_at":null}')
     or public.alarm_satiri_aktif('price_alerts', '{"enabled":true,"triggered_at":"2026-11-12T10:00:00Z"}')
     or not public.alarm_satiri_aktif('yuzde_alarmlari', '{"enabled":true}')
     or not public.alarm_satiri_aktif('gosterge_alarmlari', '{"enabled":true,"triggered_at":null}')
     or public.alarm_satiri_aktif('cizim_alarmlari', '{"enabled":false}')
     or not public.alarm_satiri_aktif('kosul_alarmlari', '{"enabled":true,"triggered_at":null}')
     or not public.alarm_satiri_aktif('kosul_alarmlari', '{"enabled":true,"tekrar":true,"triggered_at":"2026-11-30T10:00:00Z"}')
     or public.alarm_satiri_aktif('kosul_alarmlari', '{"enabled":true,"triggered_at":"2026-11-30T10:00:00Z"}')
     or public.alarm_satiri_aktif('kosul_alarmlari', '{"enabled":false,"tekrar":true}') then
    raise exception '0189: alarm_satiri_aktif tanimi ayrisiyor';
  end if;

  if not exists (select 1 from pg_constraint
                  where conname = 'app_notifications_type_check'
                    and pg_get_constraintdef(oid) like '%kosul_alarm%'
                    and pg_get_constraintdef(oid) like '%saatli_bildirim%'
                    and pg_get_constraintdef(oid) like '%cizim_alarm%'
                    and pg_get_constraintdef(oid) like '%temettu%') then
    raise exception '0189: app_notifications_type_check kosul_alarm tanimiyor';
  end if;
  raise notice '0189 tamam: kosul_alarmlari + 20 alarm tavani bes tabloda.';
end $$;
