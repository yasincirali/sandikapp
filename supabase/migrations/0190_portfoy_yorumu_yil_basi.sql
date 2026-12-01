-- 0190 — AI portföy/varlık yorumunda "Yıl başından beri" (YB) dönemi.
--
-- Neden (2026-12-01, Premium parlatma): Performans'ta ve varlık detayında YB
-- seçen kişi "Yıl başından beri dönem yorumlanmaz" okuyordu; sunucunun dönem
-- tablosu YB'yi tanımıyor, bu kısıt da kaydı reddediyordu. Aralık'ta en
-- doğal soru "bu yıl ne oldu". Başlangıç takvim yılının 1 Ocak'ı
-- (`_shared/portfoy_yorum.ts` `seciliBaslangic`).
--
-- Yalnız EKLEME: kısıt genişler, mevcut satırlar ve eski istemciler (YB
-- göndermez) etkilenmez. Yayın sırası: bu migration + `portfoy-yorumla`
-- fonksiyonu, YB'yi gönderen build'den ÖNCE.

alter table public.portfoy_yorumlari
  drop constraint if exists portfoy_yorumlari_donem_kodu_check,
  add constraint portfoy_yorumlari_donem_kodu_check
    check (
      (tur = 'secili' and donem_kodu in ('1H', '1A', '3A', '6A', '1Y', '5Y', 'YB'))
      or (tur <> 'secili' and donem_kodu is null)
    );

comment on column public.portfoy_yorumlari.donem_kodu is
  'Yalniz tur=secili: 1H/1A/3A/6A/1Y/5Y/YB — 0151, YB 0190.';
