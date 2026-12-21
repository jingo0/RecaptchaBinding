# RecaptchaWrapper.Swift.iOS

.NET for iOS and .NET MAUI bindings for the [Google reCAPTCHA Enterprise iOS SDK](https://github.com/GoogleCloudPlatform/recaptcha-enterprise-mobile-sdk), through a thin Swift wrapper. The Google SDK is linked into the package, so there is nothing else to install.

## Requirements

- `net10.0-ios` (or a MAUI app with an iOS target)
- iOS 15.0 or later
- A reCAPTCHA Enterprise iOS site key from the Google Cloud console

## Install

```bash
dotnet add package RecaptchaWrapper.Swift.iOS
```

In a multi-target MAUI app, reference it for iOS only:

```xml
<ItemGroup Condition="$(TargetFramework.Contains('-ios'))">
  <PackageReference Include="RecaptchaWrapper.Swift.iOS" Version="1.0.0" />
</ItemGroup>
```

## Use

```csharp
#if IOS
var client = await RecaptchaWrapper.RecaptchaService.CreateClientAsync("YOUR_SITE_KEY");

// Use the action names you set up for your site key, such as "login" or "signup".
var token = await client.ExecuteAsync("login");
#endif
```

Send the token to your server and verify it there with the reCAPTCHA Enterprise assessment API. Create the client once and reuse it.

## License

MIT for this binding. The package includes the Google reCAPTCHA Enterprise SDK, which Google provides under the Apache License 2.0; see `THIRD-PARTY-NOTICES.md` in the package.

Source: https://github.com/jingo0/RecaptchaBinding
