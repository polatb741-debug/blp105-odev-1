# blp105-odev-1

## Veri Modeli — Ödev 2

### Proje bağlamı

Vize projem, perakende mağazaları ve e-ticaret depolarında otonom robot ve dronlarla güvenlik olaylarının izlenmesini ele alıyor. Simülasyon kapsamındaki 923 güvenlik olayı ve 5 cihaz (3 robot, 2 drone) bu modelin başlangıç verileridir. İngiltere ve Galler için kullanılan resmî yıllık mağazadan hırsızlık istatistikleri, simülasyon olaylarından ayrı tutulur; iki veri kaynağı aynı olay tablosunda birleştirilmez.

### 2.1 Güncel ERD

```mermaid
erDiagram
    DEVICE_TYPES {
        int device_type_id PK
        varchar type_name UK
        varchar description
    }
    DEVICES {
        int device_id PK
        varchar device_name UK
        int device_type_id FK
        varchar model
        varchar status
    }
    EVENT_TYPES {
        int event_type_id PK
        varchar type_name UK
        varchar description
    }
    DATA_SOURCES {
        int source_id PK
        varchar source_name
        varchar source_kind
        varchar source_url
    }
    SECURITY_EVENTS {
        int event_id PK
        int device_id FK
        int event_type_id FK
        int source_id FK
        timestamptz occurred_at
        int response_minutes
        boolean is_resolved
    }
    OFFICIAL_STATISTICS {
        int statistic_id PK
        int source_id FK
        date period_end
        varchar measure_name
        bigint measure_value
    }

    DEVICE_TYPES ||--o{ DEVICES : "siniflandirir"
    DEVICES ||--o{ SECURITY_EVENTS : "olusturur"
    EVENT_TYPES ||--o{ SECURITY_EVENTS : "turunu belirtir"
    DATA_SOURCES ||--o{ SECURITY_EVENTS : "kaynak olur"
    DATA_SOURCES ||--o{ OFFICIAL_STATISTICS : "yayinlar"
```

**İlişkiler ve katılım**

- DEVICE_TYPES–DEVICES (1-N): Bir cihaz türü sıfır veya çok cihaza sahip olabilir; her cihaz tam olarak bir cihaz türüne aittir.
- DEVICES–SECURITY_EVENTS (1-N): Bir cihaz sıfır veya çok güvenlik olayı kaydedebilir; her güvenlik olayı tam olarak bir cihaza bağlıdır.
- EVENT_TYPES–SECURITY_EVENTS (1-N): Bir olay türü sıfır veya çok olayı sınıflandırabilir; her güvenlik olayı tam olarak bir olay türüne sahiptir.
- DATA_SOURCES–SECURITY_EVENTS (1-N): Bir veri kaynağı sıfır veya çok simülasyon olayı sağlayabilir; her güvenlik olayı tam olarak bir kaynağa bağlıdır.
- DATA_SOURCES–OFFICIAL_STATISTICS (1-N): Bir kaynak sıfır veya çok resmî istatistik kaydı yayımlayabilir; her istatistik kaydı tam olarak bir kaynağa bağlıdır.

Bu tasarımda doğrudan M-N ilişki yoktur. İleride bir olayın birden fazla güvenlik görevlisi tarafından ele alınması istenirse, olay ile görevli arasına SECURITY_EVENT_RESPONDERS gibi bir ara tablo eklenir.

### 2.2 Normalizasyon notu

| Normal form | Bu projedeki somut uygulama |
|---|---|
| 1NF | SECURITY_EVENTS tablosunda her satır tek bir olayı, occurred_at tek bir zaman değerini ve response_minutes tek bir sayısal süreyi tutar. Bir hücreye birden fazla olay türü veya cihaz listesi yazılmaz. |
| 2NF | Tabloların birincil anahtarları tek sütunludur. Örneğin DEVICES tablosunda device_id, device_name, device_type_id, model ve status alanlarını belirler; bileşik anahtarın yalnızca bir parçasına bağlı sütun yoktur. |
| 3NF | Cihaz türünün adı device_type_id tarafından belirlenir. Bu nedenle type_name DEVICES tablosunda tekrarlanmaz; DEVICE_TYPES tablosunda tutulur. Benzer şekilde olay türü açıklaması EVENT_TYPES tablosunda tutulur. Böylece tür adı değiştiğinde çok sayıda cihaz veya olay satırını güncellemek gerekmez. |

Ayrıca DATA_SOURCES tablosu kaynak bilgisini olay ve istatistik satırlarında tekrar etmek yerine tek yerde tutar. OFFICIAL_STATISTICS tablosunda (source_id, period_end, measure_name) birleşimi için UNIQUE kısıtı düşünülür; aynı kaynağın aynı dönem ve ölçüm için yinelenen satır üretmesi önlenir.

### 2.3 İki JOIN sorusu

**Soru A — Cihaz bazında güvenlik olayları:** Her güvenlik olayının cihaz adını, cihaz türünü, olay türünü ve gerçekleşme zamanını listele.

- Tablolar: SECURITY_EVENTS (e), DEVICES (d), DEVICE_TYPES (dt), EVENT_TYPES (et).
- Birleşmeler: e.device_id = d.device_id; d.device_type_id = dt.device_type_id; e.event_type_id = et.event_type_id.
- JOIN türü: INNER JOIN. Yalnızca cihazı ve olay türü tanımlı güvenlik olayları raporlanır.

**Soru B — Hiç olay kaydetmemiş cihazlar:** Güvenlik olayı bulunmayan cihazların adını, modelini ve türünü listele.

- Tablolar: DEVICES (d), DEVICE_TYPES (dt), SECURITY_EVENTS (e).
- Birleşmeler: d.device_type_id = dt.device_type_id; d.device_id = e.device_id.
- JOIN türü: DEVICES ile SECURITY_EVENTS arasında LEFT JOIN; WHERE e.event_id IS NULL. Olayı olmayan cihazlar kaybolmadan bulunur. Cihaz türü zorunlu olduğundan DEVICE_TYPES ile INNER JOIN yapılır.

### Tasarım kararı

En önemli karar, resmî yıllık istatistikleri SECURITY_EVENTS tablosuna koymamaktı. Resmî veri ülke düzeyinde yıllık toplam, simülasyon olayları ise cihaz ve zaman düzeyinde kayıtlardır. Bunları aynı tabloda tutmak ölçü birimi ve ayrıntı düzeyini karıştırırdı. Bu nedenle OFFICIAL_STATISTICS ayrı, DATA_SOURCES ile ilişkili bir tablo olarak tasarlandı.
