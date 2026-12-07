# Font payload

- `FE31Fallback.ttf` — минимальный шрифт с одним глифом `U+FE31`
  (PRESENTATION FORM FOR VERTICAL EM DASH). Это обычная вертикальная
  черта, нарисованная с нуля; нужна для разделителей вида `👁︱ticket-status`
  в названиях каналов Discord/Vesktop. Без него Chromium рисует tofu-квадрат.
- `build_sober_fonts.py` — собирает шрифты для Sober: берёт `Builder Sans`
  и `Roboto` из локального APK Roblox, добавляет кириллицу в Builder Sans
  и кладёт результат в `asset_overlay`. Готовые шрифты Roblox в репозитории
  не распространяются.

Установка: `gentoo_multitool.sh --fonts` (или `--sober-fonts`).
