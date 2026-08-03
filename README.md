# Persian Calendar Pro 2.1 for Dank Material Shell

Fixes and features:
- Fixes the one-month date shift (12 Mordad no longer appears as 12 Shahrivar)
- Applies the selected font to the popup month, year, source note, selected date, and events
- Optional bilingual display:
  - Persian: `۱۲ مرداد`
  - Latin transliteration: `12 Mordad`
- Latin date can appear on a second line or inline
- Latin formats: short, full, no weekday, and numeric
- Full Jalali month popout
- Official Iranian holidays for 1405
- Selected important occasions
- Personal events

## Upgrade

```fish
unzip -o ~/Downloads/PersianCalendar-DMS-Pro-2.1.zip   -d ~/.config/DankMaterialShell/plugins

dms ipc call plugins reload persianCalendar
```

If hot reload fails:

```fish
dms restart
```

Open:
DMS Settings -> Plugins -> Persian Calendar Pro

Recommended:
- Persian font: Vazirmatn
- Second language: On
- Two-language layout: Second line
- Latin date format: Short
