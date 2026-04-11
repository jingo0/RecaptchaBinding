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

Reference the binding project directly:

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
| Google reCAPTCHA Enterprise Mobile SDK | `>= 18.7.0` |
| SwiftBindings.Sdk | `0.7.0` |
| iOS target | `>= 15.0` |

## Maintenance

See [UPDATE_GUIDE.md](UPDATE_GUIDE.md) for detailed instructions on:

- Updating the Google reCAPTCHA Enterprise SDK
- Updating SwiftBindings.Sdk
- Modifying the Swift wrapper
- Adapting to API changes in the generated bindings
- Packaging as a NuGet for team distribution
