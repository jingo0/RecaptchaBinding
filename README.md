# RecaptchaBinding

A .NET binding for Google reCAPTCHA Enterprise on iOS, enabling use in .NET MAUI apps via a thin Swift wrapper and auto-generated C# bindings.

## Architecture

```
┌─────────────────────────────────────────────────────┐
│       recaptcha-enterprise-mobile-sdk               │
│              (Google, via SPM)                      │
└──────────────────────┬──────────────────────────────┘
                       │
┌──────────────────────▼──────────────────────────────┐
│          RecaptchaWrapper Swift package             │
│               (thin Swift wrapper)                  │
└──────────────────────┬──────────────────────────────┘
                       │  build.sh
┌──────────────────────▼──────────────────────────────┐
│           RecaptchaWrapper.xcframework              │
│          (dynamic, fat: device + simulator)         │
└──────────────────────┬──────────────────────────────┘
                       │  SwiftBindings.Sdk
┌──────────────────────▼──────────────────────────────┐
│           RecaptchaWrapper.Swift.iOS                │
│          (auto-generated C# bindings DLL)           │
└──────────────────────┬──────────────────────────────┘
                       │  ProjectReference / NuGet
┌──────────────────────▼──────────────────────────────┐
│                  Your MAUI app                      │
└─────────────────────────────────────────────────────┘
```

## Prerequisites

- macOS with Xcode and command-line tools installed
- .NET iOS workload:
  ```bash
  sudo /usr/local/share/dotnet/dotnet workload install ios
  ```

## Getting Started

```bash
git clone https://github.com/jingo0/RecaptchaBinding.git
cd RecaptchaBinding
chmod +x build.sh
./build.sh
```

The build script handles everything: SPM resolution, both xcframework slices (device + simulator), swiftmodule installation, and C# binding generation.

The output DLL is written to:
```
Binding/RecaptchaWrapper.Swift.iOS/bin/Release/net10.0-ios/
```

## Using in a MAUI App

Install the package from NuGet:

```bash
dotnet add package RecaptchaWrapper.Swift.iOS
```

Or reference the binding project directly:

```xml
<ProjectReference Include="..\RecaptchaBinding\Binding\RecaptchaWrapper.Swift.iOS\RecaptchaWrapper.Swift.iOS.csproj" />
```

Then call reCAPTCHA from your iOS code:

```csharp
#if IOS
var client = await RecaptchaWrapper.RecaptchaService.CreateClientAsync(siteKey);
var token  = await client.ExecuteAsync(action);
#endif
```

## Dependencies

| Dependency | Version |
|---|---|
| Google reCAPTCHA Enterprise Mobile SDK | `>= 18.10.0` (resolved: 18.10.0) |
| SwiftBindings.Sdk | `11.1.4` |
| .NET SDK / Xcode | .NET 10 with Xcode 26.3 |
| iOS target | `>= 15.0` |

## Maintenance

See [UPDATE_GUIDE.md](UPDATE_GUIDE.md) for detailed instructions on:

- Updating the Google reCAPTCHA Enterprise SDK
- Updating SwiftBindings.Sdk
- Modifying the Swift wrapper
- Adapting to API changes in the generated bindings
- Packaging as a NuGet for team distribution

## Publishing to NuGet

The `Build and pack` GitHub Actions workflow builds and packs on every push and pull request, and uploads the `.nupkg` as a build artifact. Pushing a tag such as `v1.0.0` also publishes that version to nuget.org through NuGet Trusted Publishing. That needs a Trusted Publishing policy on nuget.org (owner `jingo0`, repository `RecaptchaBinding`, workflow `build.yml`) and a `NUGET_USER` repository secret with your nuget.org username.

To publish from a Mac instead:

```bash
./build.sh
cd Binding/RecaptchaWrapper.Swift.iOS
dotnet pack -c Release -o ../../artifacts
dotnet nuget push ../../artifacts/RecaptchaWrapper.Swift.iOS.1.0.0.nupkg \
  --api-key <YOUR_NUGET_API_KEY> --source https://api.nuget.org/v3/index.json
```

## License

MIT, see [LICENSE](LICENSE). The package links the Google reCAPTCHA Enterprise SDK, which is Apache 2.0; see [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
