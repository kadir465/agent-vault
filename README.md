# agent-vault

> **Production-Grade AI Agent Constitution (`AGENTS.md`) & Modular `SKILL.md` Arsenal**
> Antigravity, Claude Code, Gemini CLI, Cursor, Windsurf ve OpenAI Codex için tek merkezli (Single Source of Truth) mühendislik kuralları, mimari sınırlar ve otomatik proje başlatma deposu.

---

## 1. Mimari Felsefe (Architecture Philosophy)

1. **Yalın Kök Bağlam (Lean Root Context):** `AGENTS.md` dosyası 150 satırın altında tutulur; ajanın bağlam penceresini (context window) şişirmemek için `ARCHITECTURE.md`, `CONVENTIONS.md` ve `SECURITY.md` dosyalarına yalnızca ilgili görev gerektirdiğinde yönlendirme yapar.
2. **Tek Doğruluk Kaynağı (Single Source of Truth):** Editöre özel dosyalar (`CLAUDE.md`, `GEMINI.md`) doğrudan `@AGENTS.md` dosyasına referans verir; böylece kurallar farklı AI araçları arasında asla birbirinden kopmaz.
3. **Sıfır Kopya Maliyeti (Zero Upstream Duplication):** Kişisel ve katı mühendislik standartlarımız `skills/` altında yer alırken, topluluk tarafından güncellenen dış skiller (`superpowers`, `context7`, `ui-ux-pro-max` vb.) `scripts/external-skills.txt` üzerinden `npx skills add` komutuyla her zaman en güncel haliyle çekilir.

---

## 2. Detaylı Klasör ve Dosya Yapısı (Repository Layout)

```text
agent-vault/                                # Tüm projelere tek komutla AI mühendislik disiplini kuran ana depo kökü
├── README.md                               # Deponun kurulum mantığını, dosya açıklamalarını ve 30 saniyede proje başlatma komutlarını içeren ana kılavuz
│
├── templates/                              # Her yeni projenin kök dizinine kopyalanıp o projeye göre kalibre edilecek ana Markdown anayasa şablonları
│   ├── AGENTS.md                           # Projenin teknoloji yığınını, doğrulama komutlarını, Karpathy kurallarını ve temel ajan yasaklarını belirleyen ana anayasa dosyası
│   ├── ARCHITECTURE.md                     # Katmanlar arası tek yönlü bağımlılık sınırlarını, yasaklı import matrisini ve korumalı dizinleri tanımlayan mimari şablon
│   ├── CONVENTIONS.md                      # İsimlendirme standartlarını, katı tip güvenliğini, hata yakalama stratejisini ve standart JSON API yanıt zarfını sabitleyen kod stili şablonu
│   └── SECURITY.md                         # .env ve gizli anahtar sızıntılarını, yıkıcı veritabanı/git komutlarını ve OWASP/LLM güvenlik açıklarını engelleyen güvenlik şablonu
│
├── skills/                                 # Ajanın yalnızca ilgili görevde (On-Demand) belleğine yüklediği modüler mühendislik ve teknoloji yığını yetenekleri
│   ├── project-bootstrapper/               # Yeni veya mevcut bir projeyi güvenli şekilde tarayarak AGENTS.md ve ARCHITECTURE.md şablonlarını otomatik dolduran kurulum modülü
│   │   └── SKILL.md                        # Paket yöneticisini, test/linter komutlarını ve klasör haritasını halüsinasyon yapmadan çıkaran 4 aşamalı keşif protokolü
│   ├── strict-scope-guard/                 # Ajanın görev dışındaki dosyalara dokunmasını, gereksiz soyutlama kurmasını ve kapsam dışına çıkmasını engelleyen disiplin modülü
│   │   └── SKILL.md                        # Kod değişikliği öncesi etki alanı (blast-radius) sözleşmesini, YAGNI sadelik merdivenini ve cerrahi git diff kurallarını zorunlu kılan talimat dosyası
│   ├── verification-gate/                  # Kod değişikliği sonrası test, linter ve tip kontrollerini çalıştırıp sıfır hata kanıtı sunmadan görevin kapatılmasını yasaklayan doğrulama modülü
│   │   └── SKILL.md                        # 5 aşamalı doğrulama hattını (Diff, Typecheck, Linter, Test, Smoke Build) ve zorunlu terminal kanıt raporunu tanımlayan protokol
│   ├── python-ai-backend/                  # Python 3.11+, FastAPI, veri işleme ve yerel/bulut LLM entegrasyonları için katı servis mimarisi kurallarını uygulayan backend modülü
│   │   └── SKILL.md                        # İnce router / kalın servis ayrımını, Pydantic v2 sınır doğrulamasını, bloklamayan async I/O ve güvenli LLM/RAG çağrı standartlarını içeren kural seti
│   └── fullstack-web-app/                  # Modern React, Strict TypeScript, Next.js/Vite bileşen mimarisi ve API kontrat uyumu standartlarını uygulayan frontend modülü
│       └── SKILL.md                        # Sıfır 'any' politikasını, Zod çalışma zamanı doğrulamasını, state yönetimi hiyerarşisini ve zorunlu 4-durumlu (Loading/Empty/Error/Success) UI kurallarını içeren rehber
│
└── scripts/                                # Şablonları ve dış topluluk skillerini hedef projeye tek komutla kuran otomasyon katmanı
    ├── external-skills.txt                 # Seçilen proje profiline göre 'npx skills add' komutuyla dış repolardan (superpowers, mattpocock, context7 vb.) indirilecek güncel topluluk skilleri listesi
    ├── init-project.ps1                    # Windows PowerShell üzerinde tek komutla kök şablonları, çoklu-ajan köprülerini (CLAUDE.md/GEMINI.md) ve skilleri hedef projeye kuran otomasyon betiği
    └── init-project.sh                     # Linux ve macOS terminallerinde aynı proje ilklendirme ve skill kurulum işlemlerini çalıştıran Bash kabuk betiği
```

---

## 3. Her Dosyanın Görev Özeti (Tek Cümlelik Referans Tablosu)

| Klasör / Dosya | Tek Cümlelik Görev Açıklaması |
| :--- | :--- |
| **`README.md`** | Deponun mimari felsefesini, dosya haritasını ve 30 saniyede yeni proje ayağa kaldırma komutlarını açıklar. |
| **`templates/AGENTS.md`** | Ajanın her oturum başında okuduğu; Karpathy'nin 4 davranış kuralını, proje komutlarını ve kırmızı çizgileri içeren ana anayasa dosyasıdır. |
| **`templates/ARCHITECTURE.md`** | Dış katmanların iç katmanlara doğru tek yönlü bağımlılık akışını (`Presentation -> Application -> Domain <- Infrastructure`) ve korumalı klasörleri korur. |
| **`templates/CONVENTIONS.md`** | Python, TypeScript ve SQL için isimlendirme kurallarını, katı tip güvenliğini ve tüm API uçlarının döneceği standart JSON zarfını sabitler. |
| **`templates/SECURITY.md`** | `.env` dosyalarının okunmasını, yıkıcı (`DROP`, `rm -rf`, `git reset --hard`) komutların onaysız çalıştırılmasını ve prompt/SQL enjeksiyonlarını engeller. |
| **`skills/project-bootstrapper/SKILL.md`** | Mevcut kod tabanının kilit dosyalarını ve klasör ağacını tarayarak `AGENTS.md` ve `ARCHITECTURE.md` içindeki `{{PLACEHOLDER}}` alanlarını gerçek verilerle doldurur. |
| **`skills/strict-scope-guard/SKILL.md`** | Ajanın sadece istenen dosyalara dokunmasını, YAGNI merdivenine uymasını ve komşu kodlarda "temizlik" adı altında istenmeyen değişiklik yapmamasını sağlar. |
| **`skills/verification-gate/SKILL.md`** | Her kod düzenlemesinden sonra sırasıyla Diff, Typecheck, Linter, Test ve Build kontrollerini çalıştırıp gerçek terminal kanıtı sunmadan görevi kapatmayı yasaklar. |
| **`skills/python-ai-backend/SKILL.md`** | Python 3.11+, FastAPI, Pydantic v2, asenkron veritabanı ve LLM/RAG boru hatlarında katmanlı mimari, timeout/retry ve yapılandırılmış çıktı kurallarını zorunlu kılar. |
| **`skills/fullstack-web-app/SKILL.md`** | React ve TypeScript projelerinde `any` yasağını, Zod ile API kontrat doğrulamasını, doğru state hiyerarşisini ve 4-durumlu UI (Loading/Empty/Error/Success) tasarımını dayatır. |
| **`scripts/external-skills.txt`** | `obra/superpowers`, `mattpocock/skills`, `context7`, `ui-ux-pro-max`, `impeccable` ve `K-Dense` gibi dış topluluk skillerinin profil bazlı (`core`, `fullstack`, `science`, `research`) kayıt listesidir. |
| **`scripts/init-project.ps1`** | Windows ortamında hedef proje klasörüne kök şablonları, `CLAUDE.md`/`GEMINI.md` köprülerini ve seçilen profile uygun skilleri tek komutla kuran PowerShell betiğidir. |
| **`scripts/init-project.sh`** | Linux, macOS ve WSL/Git Bash ortamlarında hedef projeyi şablonlar ve skillerle 30 saniyede ayağa kaldıran POSIX uyumlu Bash betiğidir. |

---

## 4. Hızlı Başlangıç: Git'ten Çekip Yeni Projeyi 30 Saniyede Ayağa Kaldırma

### 1. Bu Depoyu Bilgisayarına Klonla (Tek Seferlik)
```bash
git clone https://github.com/kadir465/agent-vault.git ~/agent-vault
```

### 2. Herhangi Bir Projeye Tek Komutla Kur

#### Windows (PowerShell)
```powershell
# Sadece çekirdek kurulum (4 kök şablon + 3 çekirdek disiplin skilli)
.\scripts\init-project.ps1 -TargetPath "C:\path\to\project" -Profile core

# Fullstack kurulum + dış topluluk skilleri (superpowers, context7, ui-ux-pro-max, impeccable)
.\scripts\init-project.ps1 -TargetPath "C:\path\to\project" -Profile fullstack -InstallExternal
```

#### Linux / macOS (Bash)
```bash
chmod +x ./scripts/init-project.sh
./scripts/init-project.sh --target /path/to/project --profile backend --install-external
```

### 3. Desteklenen Kurulum Profilleri (`-Profile` / `--profile`)

| Profil | Kök Şablonlar | Kurulan Yerel Vault Skilleri | İndirilen Dış Topluluk Skilleri (`-InstallExternal`) |
| :--- | :--- | :--- | :--- |
| **`core`** | 4 Şablonun Tamamı | `project-bootstrapper`, `strict-scope-guard`, `verification-gate` | `core` (`superpowers`, `mattpocock`, `context7`) |
| **`backend`** | 4 Şablonun Tamamı | `core` + `python-ai-backend` | `core` |
| **`fullstack`** | 4 Şablonun Tamamı | `core` + `python-ai-backend`, `fullstack-web-app` | `core` + `fullstack` (`ui-ux-pro-max`, `impeccable`) |
| **`science`** | 4 Şablonun Tamamı | `core` + `python-ai-backend` | `core` + `science` (`K-Dense scientific-agent-skills`) |
| **`research`** | 4 Şablonun Tamamı | `core` | `core` + `research` (`last30days`) |
| **`all`** | 4 Şablonun Tamamı | Tüm 5 yerel skill | Tüm dış topluluk skilleri |

### 4. Kurulum Sonrası İlk Ajan Komutu (Post-Init Step)
Hedef projeyi kodlama ajanında (Antigravity, Cursor, Claude Code) aç ve ilk olarak şu komutu ver:
> **"Use the `project-bootstrapper` skill to inspect this repository and populate `AGENTS.md` and `ARCHITECTURE.md`."**

---

## 5. Önerilen Global Makine Araçları (Bilgisayara Bir Kez Kurulanlar)

Proje içine değil, doğrudan işletim sistemine kurularak tüm ajan oturumlarında %60–%90 token tasarrufu sağlayan yardımcı CLI/MCP araçları:
- **Context7 (`@upstash/context7-mcp`):** Kütüphanelerin güncel sürüme özel canlı dokümantasyonunu LLM bağlamına çeker; eski API halüsinasyonlarını önler.
- **RTK (Rust Token Killer):** Tekrarlayan uzun terminal ve test çıktılarını LLM bağlam penceresine girmeden önce sıkıştırır.
- **Graphify (`graphifyy`):** Büyük kod tabanlarının AST / bilgi grafiğini çıkararak ajanın körlemesine dosya aramasını önler.
- **Caveman:** Ajan yanıtlarındaki gereksiz sohbet cümlelerini budayarak yüksek sinyalli, özlü çıktı üretmesini sağlar.
