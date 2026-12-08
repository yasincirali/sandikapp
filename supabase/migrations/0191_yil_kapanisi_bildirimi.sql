-- 0191 — Takvim kancasına yeni an: "yıl kapanışı" (2026-12-08)
--
-- ## Neden
-- Görünürlük turu sabah önerisi #1 (yasin 2026-12-08 "1,2,5 yap"). 26 Aralık
-- anı (0087) özeti açıyor; yılın asıl kapandığı gün 31 Aralık ve yıllık rapor
-- (kâr, temettü, stopaj tek belgede) o akşam anlam kazanıyor. Tek push:
-- Premium kullanıcıya "yıllık raporun hazır", ücretsize "özetin hazır" +
-- "yıllık rapor Premium'da" satırı. Deneme vaadi yok (sunucu deneme hakkını
-- bilmez; metin `yilKapanisMesaji`).
--
-- ## Neden 0087'ye dokunulmadı
-- `trigger_calendar_nudge_yil_sonu()` ve 26 Aralık işi aynen kalır. Yeni
-- fonksiyon aynı edge function'a `{"occasion":"year_end_report"}` gider;
-- defter satırı ayrı anahtardır, 26 Aralık gönderimi bu anı susturmaz.
-- Push verisindeki occasion `year_end_recap` kalır: mağazadaki her build onu
-- Profil'e (özet afişi) yönlendiriyor; eski build için yeni istemci kodu gerekmez.
--
-- ## Zamanlama
-- 31 Aralık 20:00 TR = 17:00 UTC (TR sabit UTC+3). Tek atış: defter
-- `calendar_nudge_log(occasion='year_end_report', period='<yıl>-12-01')`;
-- fonksiyon TR tarihinin 26 Ara–10 Oca penceresinde olduğunu da denetler.
-- Sessiz saatler ve iOS 'passive' önem 26 Aralık yoluyla aynı.

create or replace function public.trigger_calendar_nudge_yil_kapanisi()
returns void
language plpgsql
security definer
set search_path = public, vault, net
as $$
begin
  perform net.http_post(
    url := public.edge_function_url('calendar-nudge'),
    headers := public.cron_headers('calendar_nudge_cron_secret'),
    body := jsonb_build_object('occasion', 'year_end_report'),
    timeout_milliseconds := 60000
  );
end;
$$;

revoke all on function public.trigger_calendar_nudge_yil_kapanisi() from public, anon, authenticated;

select cron.unschedule(jobid) from cron.job where jobname = 'calendar-nudge-year-close';
select cron.schedule('calendar-nudge-year-close', '0 17 31 12 *',
  $$select public.trigger_calendar_nudge_yil_kapanisi()$$);

-- Projede tüm cron işleri kapalıysa (yerel yığın / donmuş proje) bu iş de
-- kapalı kurulur (0087/0119/0142/0174 kuralı).
do $$
begin
  if exists (select 1 from cron.job where jobname <> 'calendar-nudge-year-close')
     and not exists (select 1 from cron.job
                      where jobname <> 'calendar-nudge-year-close' and active) then
    perform cron.alter_job(job_id := jobid, active := false)
       from cron.job where jobname = 'calendar-nudge-year-close';
    raise notice '0191: projede tum cron isleri kapali — calendar-nudge-year-close da kapali kuruldu.';
  end if;
end $$;

do $$
begin
  if not exists (select 1 from cron.job
                  where jobname = 'calendar-nudge-year-close'
                    and schedule = '0 17 31 12 *') then
    raise exception '0191: calendar-nudge-year-close cron isi kurulmadi';
  end if;
  if has_function_privilege('authenticated', 'public.trigger_calendar_nudge_yil_kapanisi()', 'EXECUTE')
     or has_function_privilege('anon', 'public.trigger_calendar_nudge_yil_kapanisi()', 'EXECUTE') then
    raise exception '0191: trigger_calendar_nudge_yil_kapanisi istemciden cagrilabilir olmamali';
  end if;
  -- Fonksiyon Premium metnini seçmek için okur (0116 grant'i).
  if not has_table_privilege('service_role', 'public.premium_haklari', 'SELECT') then
    raise exception '0191: service_role premium_haklari okuyamiyor';
  end if;
  raise notice '0191 tamam: yil kapanisi bildirimi kuruldu.';
end $$;
