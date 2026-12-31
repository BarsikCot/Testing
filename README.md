# Eclipse

Минималистичный UIKit-интерфейс TikTok/YouTube-клиента по дизайну из `Group 4.pdf`.

## Экраны

- Onboarding с заголовком и кнопкой **Continue**.
- **Sign In** с отдельными кнопками **Continue with YouTube** и **Continue with TikTok**.
- Демо-форма входа для выбранного сервиса.
- Светлая и тёмная темы через `UITraitCollection`.
- Плашка **Eclipse** в зоне физического notch/Dynamic Island с адаптацией под тему.

Третий экран с поиском пока не реализован.

## Сборка IPA

Workflow `.github/workflows/build-ipa.yml` собирает неподписанный IPA через GitHub Actions:

```bash
gh workflow run build-ipa.yml --ref arena/59df0534-testing
```

Локально:

```bash
xcodegen generate
xcodebuild -scheme HelloApp -configuration Release -sdk iphoneos \
  CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO
```

IPA нужно подписать через iLoader/AltStore перед установкой на iPhone.
