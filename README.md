# RecaptchaWrapper.Swift.iOS

[![NuGet](https://img.shields.io/nuget/v/RecaptchaWrapper.Swift.iOS.svg)](https://www.nuget.org/packages/RecaptchaWrapper.Swift.iOS)
[![Build](https://github.com/jingo0/RecaptchaBinding/actions/workflows/build.yml/badge.svg)](https://github.com/jingo0/RecaptchaBinding/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Add Google reCAPTCHA Enterprise to your .NET MAUI or .NET for iOS app. This package binds Google's [reCAPTCHA Enterprise iOS SDK](https://github.com/GoogleCloudPlatform/recaptcha-enterprise-mobile-sdk) and includes it, so one `dotnet add package` is all you need to get reCAPTCHA tokens for login, signup or your own actions.

iOS only for now; Android is not supported yet.

## Requirements

- .NET 10 with the iOS workload (`net10.0-ios`)
- iOS 15.0 or later
- A reCAPTCHA Enterprise site key for iOS

## Installation

```bash
dotnet add package RecaptchaWrapper.Swift.iOS
```

In a multi-targeted MAUI project, reference it for iOS only:

```xml
<ItemGroup Condition="$(TargetFramework.Contains('-ios'))">
  <PackageReference Include="RecaptchaWrapper.Swift.iOS" Version="1.1.0" />
</ItemGroup>
```

## Usage

```csharp
#if IOS
var client = await RecaptchaWrapper.RecaptchaService.CreateClientAsync("YOUR_SITE_KEY");
var token = await client.ExecuteAsync(RecaptchaWrapper.RecaptchaStandardAction.Login);
#endif
```

Create the client once and reuse it. Send the token to your backend and verify it with the reCAPTCHA Enterprise assessment API; the package README has [a server-side example](Binding/RecaptchaWrapper.Swift.iOS/README.md#verify-the-token-on-your-server).

The [package README](Binding/RecaptchaWrapper.Swift.iOS/README.md) covers custom action names, timeouts, the errors each call can throw, and a full MAUI login page.

## Building from source

Requires macOS with Xcode 26.3 and the .NET 10 iOS workload.

```bash
./build.sh
cd Binding/RecaptchaWrapper.Swift.iOS
dotnet pack -c Release -o ../../artifacts
```

See [UPDATE_GUIDE.md](UPDATE_GUIDE.md) for updating the Google SDK or the bindings toolchain.

## License

MIT. The package includes the Google reCAPTCHA Enterprise SDK, licensed under Apache 2.0. See [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
