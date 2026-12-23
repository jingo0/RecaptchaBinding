# RecaptchaWrapper.Swift.iOS

Google reCAPTCHA Enterprise for .NET MAUI and .NET for iOS apps. This package binds Google's [reCAPTCHA Enterprise iOS SDK](https://github.com/GoogleCloudPlatform/recaptcha-enterprise-mobile-sdk) through a thin Swift wrapper. The Google SDK is linked into the package, so there is nothing else to install.

iOS only for now; Android is not supported yet.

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
  <PackageReference Include="RecaptchaWrapper.Swift.iOS" Version="1.1.0" />
</ItemGroup>
```

## Use

```csharp
#if IOS
using RecaptchaWrapper;

var client = await RecaptchaService.CreateClientAsync("YOUR_SITE_KEY");

// Google's predefined actions
var token = await client.ExecuteAsync(RecaptchaStandardAction.Login);

// Or your own action name, as set up for your site key
var checkoutToken = await client.ExecuteAsync("checkout");

// Both forms take an optional timeout in milliseconds
var timedToken = await client.ExecuteAsync(RecaptchaStandardAction.Signup, 10000);
#endif
```

Send the token to your server and verify it there with the reCAPTCHA Enterprise assessment API. Create the client once, as early as you can, and reuse it.

## Errors

`CreateClientAsync` and `ExecuteAsync` throw `Swift.Runtime.SwiftException` when reCAPTCHA fails. For errors from the Google SDK, the message has a fixed format:

```
reCAPTCHA error <code>: <message>
```

`<code>` is Google's `RecaptchaErrorCode`:

| Code | Meaning | What to do |
|------|---------|------------|
| 0 | Unknown error | Retry later |
| 1 | Can't reach Google's servers | Retry; check network access |
| 2 | Invalid site key | Check the key in the Google Cloud console |
| 3 | Key can't be used on iOS | Use an iOS key |
| 4 | Key doesn't allow this app's bundle ID | Add the bundle ID to the key |
| 5 | Invalid action name | See Google's action name rules |
| 6 | Invalid timeout | Use a larger timeout |
| 7 | No network on the device | Retry when the device is online |
| 100 | Internal SDK error | Retry after a short wait |

Any other failure is also a `SwiftException`, without the `reCAPTCHA error` prefix. To read the code:

```csharp
static int? RecaptchaErrorCode(Swift.Runtime.SwiftException ex)
{
    const string prefix = "reCAPTCHA error ";
    var colon = ex.Message.IndexOf(':');
    return ex.Message.StartsWith(prefix) && colon > prefix.Length
        && int.TryParse(ex.Message.AsSpan(prefix.Length, colon - prefix.Length), out var code)
        ? code : null;
}
```

## MAUI login example

A login page that creates the client when the page opens and adds a token to the login request. `LoginButton`, `EmailEntry`, `PasswordEntry` and `ErrorLabel` are named controls in the page's XAML, and `SignInAsync` stands for your own call to your server.

```csharp
#if IOS
using RecaptchaWrapper;
using Swift.Runtime;
#endif

public partial class LoginPage : ContentPage
{
#if IOS
    const string SiteKey = "YOUR_SITE_KEY";
    static Task<RecaptchaService>? recaptchaClient;
#endif

    public LoginPage()
    {
        InitializeComponent();
#if IOS
        recaptchaClient ??= RecaptchaService.CreateClientAsync(SiteKey);
#endif
    }

    async void OnLoginClicked(object sender, EventArgs e)
    {
        LoginButton.IsEnabled = false;
        ErrorLabel.Text = "";
        try
        {
            string? token = null;
#if IOS
            recaptchaClient ??= RecaptchaService.CreateClientAsync(SiteKey);
            var client = await recaptchaClient;
            token = await client.ExecuteAsync(RecaptchaStandardAction.Login, 10000);
#endif
            await SignInAsync(EmailEntry.Text, PasswordEntry.Text, token);
        }
#if IOS
        catch (SwiftException ex)
        {
            if (recaptchaClient?.IsFaulted == true)
                recaptchaClient = null; // try creating the client again next time

            ErrorLabel.Text = ex.Message.StartsWith("reCAPTCHA error 1:") || ex.Message.StartsWith("reCAPTCHA error 7:")
                ? "Check your connection and try again."
                : "Couldn't verify this sign-in. Please try again.";
        }
#endif
        finally
        {
            LoginButton.IsEnabled = true;
        }
    }

    Task SignInAsync(string email, string password, string? recaptchaToken) =>
        throw new NotImplementedException("Send these to your server.");
}
```

## License

MIT for this binding. The package includes the Google reCAPTCHA Enterprise SDK, which Google provides under the Apache License 2.0; see `THIRD-PARTY-NOTICES.md` in the package.

Source: https://github.com/jingo0/RecaptchaBinding
