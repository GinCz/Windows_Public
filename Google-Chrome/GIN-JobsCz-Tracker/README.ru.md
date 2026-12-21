<div align="center">

# GIN Job Tracker (`v010`)

**Язык:** [🇬🇧 English](README.md) | 🇷🇺 **Русский** | [🇨🇿 Čeština](README.cs.md)

![Platform](https://img.shields.io/badge/Browser-Chrome%20%7C%20Cent%20Browser%20%7C%20Edge-4285F4?logo=googlechrome&logoColor=white)
![Manifest](https://img.shields.io/badge/Manifest-V3-10B981)
![Version](https://img.shields.io/badge/Version-v010-brightgreen)
![Portals](https://img.shields.io/badge/Portals-24%20Supported-blue)
![License](https://img.shields.io/badge/License-MIT-blue)

Минималистичное расширение для Cent Browser / Chrome, которое отмечает ваши отклики на **24 чешских и международных порталах работы** прямо цветом иконки справа сверху — без всплывающих окон и баннеров на странице.

**[⬇️ Скачать GIN-JobsCz-Tracker_v010.zip](https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker/GIN-JobsCz-Tracker_v010.zip)** • **[🚀 Установщик в 1 клик (.cmd)](https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker/GIN-JobsCz-Tracker_Install_v012.cmd)**

</div>

---

## 🎯 Как работает
Никаких окон и наложений на страницу — только иконка в правой верхней панели:
- **Серая иконка (`⚪`)** — вы на этой вакансии впервые (отклик ещё не отправлялся) или это обычная страница.
- **Зелёная галочка (`✅`)** — отклик уже отправлен (`Odeslat odpověď`, `Submit application` и т.п.). При наведении мыши на иконку показываются портал, точная дата/время (`DD.MM.YYYY HH:MM`) и ID вакансии.
- **Ручное переключение в 1 клик** — нажатие на иконку на странице любой поддерживаемой вакансии вручную переключает статус `Серый ↔ Зелёная галочка`.
- **Обновление с GitHub по правому клику** — правый клик по иконке → **Update from GitHub** проверяет новую версию в `GinCz/Windows_Public` и сразу скачивает свежий архив (или показывает `OK`).
- **Бессрочное хранение и бэкап в 1 файл:** данные лежат в `chrome.storage.local` (~50 000+ вакансий). Правый клик по иконке → **Backup History (Export JSON)** сохраняет всю историю в 1 файл `.json`, а **Restore History (Import JSON)** восстанавливает её после чистой переустановки.

---

## 🌍 Поддерживаемые порталы (24)

### 🇨🇿 Чехия
- **Jobs.cz**, **Práce.cz**, **Profesia.cz**, **StartupJobs.cz**, **VolnáMísta.cz**, **HitPráce.cz**, **JenPráce.cz**, **DobráPráce.cz**, **NaBrigádu** (`.cz` / `.info`), **Bazoš.cz** (`prace.bazos.cz`), **Cocuma.cz**, **Fajn-Brigády.cz**, **ÚřadPráce.cz**, **Atmoskop.cz**

### 🌐 Международные и удалёнка
- **LinkedIn Jobs**, **Indeed** (`indeed.com`, `cz.indeed.com`), **Glassdoor**, **Arc.dev**, **Jobeka** (`.com` / `.cz`), **No Fluff Jobs**, **Welcome to the Jungle**, **Jooble**, **RemoteOK**, **We Work Remotely**, **Monster**

---

## 📦 Установка в Cent Browser / Google Chrome
1. Скачайте **[GIN-JobsCz-Tracker_v010.zip](https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker/GIN-JobsCz-Tracker_v010.zip)** и распакуйте в постоянную папку (например, `D:\AI\Extensions\GIN-JobsCz-Tracker\`).
2. Откройте `chrome://extensions/`.
3. Включите **Режим разработчика** → **Загрузить распакованное расширение** (или нажмите **Обновить ↻**, если обновляете).
4. Закрепите иконку на панели инструментов справа сверху.
