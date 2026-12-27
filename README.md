# KissClient Telegram

Нативное iOS-приложение Swift/UIKit с белой плашкой **KissClient + боксёр** в зоне физического notch/Dynamic Island и реальным Telegram-клиентом на TDLib/MTProto.

## Возможности

- вход по номеру телефона и коду из Telegram;
- двухфакторная авторизация и регистрация нового аккаунта;
- список чатов, история сообщений и отправка текстовых сообщений;
- поиск публичного чата по username и выход из аккаунта;
- сохранение сессии TDLib в Application Support;
- белая плашка **KissClient + боксёр**, выровненная по линии статус-бара.

Приложение собирается в **неподписанный `.ipa`** через GitHub Actions и может быть подписано через iLoader/AltStore. Для бесплатного Apple ID подпись обычно действует 7 дней.

## Настройка Telegram API

1. Откройте **GitHub → Settings → Secrets and variables → Actions** для репозитория.
2. Добавьте secret `TELEGRAM_API_HASH` со своим API hash с [my.telegram.org](https://my.telegram.org). Значение хеша не нужно присылать в чат.
3. API ID уже указан в workflow как `29384758`; при необходимости его можно заменить в `.github/workflows/build-ipa.yml`.

Во время сборки скрипт `Scripts/inject_telegram_config.py` создаёт `TelegramConfig.plist` **только внутри собранного `.app`**. Хеш не записывается в исходный код, README или логи. При этом он будет вшит в собранный IPA для работы TDLib: артефакт нужно считать чувствительным и не публиковать публично.

## Сборка IPA

1. Запушьте изменения в ветку и откройте **Actions → Build IPA → Run workflow**.
   Для текущей ветки можно запустить:
   ```bash
   gh workflow run build-ipa.yml --ref arena/59df0534-testing
   ```
2. Дождитесь завершения задания и скачайте артефакт **HelloApp.ipa**.
3. Подпишите IPA через iLoader своим Apple ID и установите на iPhone.

## Локальная сборка

```bash
brew install xcodegen
xcodegen generate
xcodebuild -scheme HelloApp -configuration Release -sdk iphoneos \
  CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO
```

Для локальной сборки с Telegram API задайте переменные окружения `TELEGRAM_API_ID` и `TELEGRAM_API_HASH`, затем выполните:

```bash
python3 Scripts/inject_telegram_config.py /path/to/HelloApp.app
```

## Параметры

- Bundle ID: `com.example.HelloApp` (меняется в `project.yml`)
- Мин. версия iOS: `14.0`
- TDLibKit: `1.5.2-tdlib-1.8.71-96f502d3`

Выравнивание плашки на физическом iPhone 13 ещё требует визуальной проверки после установки.
