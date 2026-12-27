# HelloApp — тест сборки IPA

Нативное iOS-приложение (Swift/UIKit) с тестовым интерфейсом:
- белая плашка **KissClient + боксёр** в зоне физического notch/Dynamic Island, выровненная по линии статус-бара;
- иллюстрация и SVG-ассеты в `Assets/`;
- надпись **hello** и кнопка с alert;
- Liquid Glass–стиль: blur, tint и переключатель эффекта;
- кнопки Meow, haptic feedback и смена фона.

Цель — проверить, что код можно собрать в `.ipa` прямо в GitHub Actions
и установить через сайдлоадер (iLoader / AltStore и т.п.).

## Как собрать IPA

1. Запушь этот репозиторий на GitHub (на ветку `main`).
2. В репозитории открой **Actions → Build IPA → Run workflow**.
   (Также сборка запускается автоматически при push в `main`.)
3. Когда прогон завершится, скачай артефакт **HelloApp.ipa** в секции Artifacts.

Проект генерируется утилитой [XcodeGen](https://github.com/yonaskolb/XcodeGen)
из `project.yml`, поэтому `.xcodeproj` в репозитории не нужен (он игнорируется).

## Как установить на устройство

Скачанный `HelloApp.ipa` — **неподписанный**. Сайдлоадер (iLoader/AltStore)
подпишет его твоим Apple ID прямо на устройстве. Для бесплатного аккаунта
подпись действует 7 дней.

## Локальная сборка (по желанию)

```bash
brew install xcodegen
xcodegen generate
xcodebuild -scheme HelloApp -configuration Release -sdk iphoneos \
  CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO
```

## Параметры

- Bundle ID: `com.example.HelloApp` (меняется в `project.yml`)
- Мин. версия iOS: `14.0` (меняется в `project.yml`)
