<div align="center">

# GIN Jobs.cz Tracker (`v003`)

**Язык:** [🇬🇧 English](README.md) | 🇷🇺 **Русский** | [🇨🇿 Čeština](README.cs.md)

![Platform](https://img.shields.io/badge/Browser-Chrome%20%7C%20Cent%20Browser%20%7C%20Edge-4285F4?logo=googlechrome&logoColor=white)
![Manifest](https://img.shields.io/badge/Manifest-V3-10B981)
![Version](https://img.shields.io/badge/Version-v003-brightgreen)
![License](https://img.shields.io/badge/License-MIT-blue)

Минималистичное расширение для Chromium / Cent Browser, которое отмечает отклики на **Jobs.cz** прямо цветом иконки на панели инструментов — без всплывающих окон и баннеров на странице.

**[⬇️ Скачать GIN-JobsCz-Tracker_v003.zip](https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker/GIN-JobsCz-Tracker_v003.zip)**

</div>

---

## 🎯 Зачем нужно расширение
На сайте **Jobs.cz** (`/rpd/<ID>/` и `/jof/<ID>/`) при повторном заходе через неделю или месяц не видно, нажимали ли вы уже **Odpovědět** или **Odeslat odpověď** на эту вакансию.

**GIN Jobs.cz Tracker** решает проблему максимально чисто — только через иконку справа сверху (рядом с ClearCache / uBlock):
- **Серая иконка (`⚪`)** — вы на этой вакансии впервые (отклик ещё не отправлялся) либо это обычная страница.
- **Зелёная галочка (`✅`)** — отклик уже был отправлен (нажата кнопка **Odpovědět** или **Odeslat odpověď**). При наведении мыши на иконку показывается точная дата и время (`DD.MM.YYYY HH:MM`).
- **Ручное переключение в 1 клик** — нажатие на саму иконку на странице вакансии переключает статус `Серый ↔ Зелёный`.

---

## 📦 Установка в Cent Browser / Google Chrome
1. Скачайте **[GIN-JobsCz-Tracker_v003.zip](https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker/GIN-JobsCz-Tracker_v003.zip)** и распакуйте в постоянную папку (например, `D:\AI\Extensions\GIN-JobsCz-Tracker\`).
2. Откройте `chrome://extensions/` в браузере.
3. Включите **Режим разработчика** (переключатель справа сверху).
4. Нажмите **Загрузить распакованное расширение** и выберите распакованную папку.
5. Закрепите иконку расширения на панели инструментов справа сверху.

---

## 🔄 Изменения в `v003`
- Интерфейс расширения и подсказки полностью переведены на **английский язык**.
- Упрощена цветовая схема: **серая иконка** (не отправлено) и **зелёная галочка** (уже отправлено); красная иконка полностью убрана.
- Добавлена документация на трёх языках (`EN`, `RU`, `CS`) и прямая ссылка на архив в публичном репозитории.
