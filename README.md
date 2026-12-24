# pet-01

Digital health record & shareable Passport PDF app for pets (Flutter + Material 3).

- **Live app:** https://saicharunya22k24-collab.github.io/pet-01/
- Source code: `Source-Code/`
- 30 Prompts & Starter Guide: `pet_health_30_prompts.md`

## Run locally

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
```

On first launch the app loads realistic demo pets (a senior dog with a critical
allergy, a puppy due for a booster, and an indoor cat) so vaccination status,
booster reminders, and the shareable Passport PDF can be previewed immediately.
Data is stored offline on the device.

## Deployment

`.github/workflows/deploy-web.yml` runs `flutter analyze`, `flutter test`, and
`flutter build web --release --base-href "/pet-01/"` on pushes to `main`, then
publishes `Source-Code/build/web` to GitHub Pages.
