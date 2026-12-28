# RecaptchaBinding Update Guide

This guide covers every maintenance scenario for the binding stack:

```
recaptcha-enterprise-mobile-sdk  (Google, via SPM)
         ↓
RecaptchaWrapper Swift package   (thin Swift wrapper)
         ↓  build.sh
RecaptchaWrapper.xcframework     (dynamic, fat: device + simulator)
         ↓  SwiftBindings.Sdk
RecaptchaWrapper.Swift.iOS       (auto-generated C# bindings DLL)
         ↓  ProjectReference / NuGet
Your MAUI app
```

---

## 1. Updating the Google reCAPTCHA Enterprise SDK

Run this whenever Google ships a new SDK release. The weekly `Check for a new reCAPTCHA SDK` workflow does step 1 for you: when Google tags a newer release, it opens a PR that bumps `Package.swift` and `Package.resolved` and starts a build on it.

1. Open `RecaptchaWrapper/Package.swift` and update the version floor:
   ```swift
   // Before
   .upToNextMajor(from: "18.10.0")

   // After — set to the new minimum version
   .upToNextMajor(from: "18.x.0")
   ```

2. From the `RecaptchaBinding/` root, rebuild everything:
   ```bash
   ./build.sh
   ```
   This resolves the updated SPM dependency, rebuilds both xcframework slices, and regenerates the C# bindings in one shot.

3. Open `Binding/RecaptchaWrapper.Swift.iOS/bin/Release/net10.0-ios/` and verify the DLL timestamp updated.

4. Build the MAUI app and confirm it compiles:
   ```bash
   dotnet build /Users/dhanalshah/RecaptchaDemoApp/RecaptchaDemoApp.csproj -f net10.0-ios
   ```

5. If the SDK changed any API surface (method renamed, new required parameter, etc.) the build will fail with a C# compiler error pointing at `MainPage.xaml.cs`. Update those call sites to match the new generated API — see [Section 4](#4-adapting-to-api-changes-in-the-generated-bindings) below.

---

## 2. Updating SwiftBindings.Sdk

Run this when a new version of the dotnet Swift bindings toolchain is released.

1. Check the current version in `Binding/RecaptchaWrapper.Swift.iOS/RecaptchaWrapper.Swift.iOS.csproj`:
   ```xml
   <Project Sdk="SwiftBindings.Sdk/11.1.4">
   ```

2. Update to the new version number:
   ```xml
   <Project Sdk="SwiftBindings.Sdk/11.x.y">
   ```

3. Rebuild:
   ```bash
   ./build.sh
   ```

4. Verify the binding DLL was regenerated and the MAUI app still compiles.

---

## 3. Modifying the Swift Wrapper

Run this when you need to expose new reCAPTCHA API surface to C#, or change how the wrapper calls the SDK.

1. Locate the Swift source files:
   ```
   RecaptchaWrapper/Sources/RecaptchaWrapper/
   ```

2. Make your changes. Keep the wrapper thin — it should only:
   - Convert `async/await` Swift APIs to a form the bindings generator can emit as `Task<T>` in C#
   - Rename symbols that would be awkward in C# (e.g. avoid Swift backtick-escaped names)
   - Re-export only the types the MAUI app actually needs

3. Rebuild:
   ```bash
   ./build.sh
   ```

4. Inspect the generated C# in the binding DLL (use a decompiler such as ILSpy or `dotnet-ilrepack`) to confirm the new symbols appear as expected.

5. Update the MAUI app call sites if you renamed or added methods.

---

## 4. Adapting to API Changes in the Generated Bindings

If a build fails in the MAUI app after a `build.sh` run, the generated C# API surface changed. Fix it as follows:

1. Find the generated type names by browsing:
   ```
   Binding/RecaptchaWrapper.Swift.iOS/bin/Release/net10.0-ios/
   ```
   Use ILSpy, `dotnet tool install -g dotnet-symbol`, or just let IntelliSense guide you after referencing the DLL.

2. Open `RecaptchaDemoApp/MainPage.xaml.cs` and update the two call sites under the `#if IOS` block:
   ```csharp
   // Current call sites — update namespace / method names to match new generated API
   var client = await RecaptchaWrapper.RecaptchaService.CreateClientAsync(siteKey);
   var token  = await client.ExecuteAsync(action);
   ```

3. Rebuild the MAUI app to confirm the fix.

---

## 5. Setting Up on a New Machine or CI

Prerequisites (run once per machine):

```bash
# Install the .NET iOS workload
sudo /usr/local/share/dotnet/dotnet workload install ios

# Xcode command-line tools must be present
xcode-select --install
```

Then to get a working build from scratch:

```bash
git clone <your-repo-url>
cd RecaptchaBinding
chmod +x build.sh
./build.sh
```

The script handles everything: SPM resolution, both xcframework slices, swiftmodule installation, and C# binding generation.

---

## 6. Packaging as a NuGet (for team distribution)

Use this instead of a `ProjectReference` when sharing with a team or across repositories.

1. Build the binding:
   ```bash
   ./build.sh
   ```

2. Pack:
   ```bash
   cd Binding/RecaptchaWrapper.Swift.iOS
   dotnet pack -c Release
   ```
   The `.nupkg` is written to `bin/Release/`.

3. Publish to your feed (choose one):

   **Local folder feed**
   ```bash
   # Add to nuget.config in your MAUI solution
   <add key="Local" value="/path/to/local-feed" />

   # Copy the package
   cp bin/Release/RecaptchaWrapper.Swift.iOS.*.nupkg /path/to/local-feed/
   ```

   **GitHub Packages**
   ```bash
   dotnet nuget push bin/Release/RecaptchaWrapper.Swift.iOS.*.nupkg \
     --source "https://nuget.pkg.github.com/<org>/index.json" \
     --api-key <YOUR_GITHUB_PAT>
   ```

4. In the consuming MAUI app, replace the `ProjectReference` with a `PackageReference`:
   ```xml
   <!-- Remove this -->
   <ProjectReference Include="..\RecaptchaBinding\Binding\RecaptchaWrapper.Swift.iOS\RecaptchaWrapper.Swift.iOS.csproj" />

   <!-- Add this -->
   <PackageReference Include="RecaptchaWrapper.Swift.iOS" Version="1.0.0" />
   ```

---

## 7. Releasing to nuget.org

1. Update `<Version>` in the binding csproj if you want it to match (CI uses the tag's version either way).
2. Create a GitHub release with a new tag such as `v1.0.1` (or `1.0.1`) on `main`.
3. The `Build and pack` workflow builds, packs and publishes that version through NuGet Trusted Publishing (policy: owner `jingo0`, repository `RecaptchaBinding`, workflow `build.yml`).
4. If GitHub has no free macOS runner and the build is cancelled before it starts, the `Retry dropped builds` workflow re-runs it, up to 3 times. A build that fails after starting is not retried; fix it and re-run it from the Actions tab.

---

## What to Commit

| Path | Commit? |
|---|---|
| `RecaptchaWrapper/Package.swift` | Yes |
| `RecaptchaWrapper/Sources/` | Yes |
| `Binding/**/*.csproj` | Yes |
| `build.sh` | Yes |
| `RecaptchaWrapper.xcframework/` | No — build artifact |
| `.build/` | No — build artifact |
| `RecaptchaWrapper/.build/` | No — build artifact |
| `Binding/**/bin/` | No — build artifact |
| `Binding/**/obj/` | No — build artifact |

Recommended `.gitignore` additions:
```
.build/
RecaptchaWrapper/.build/
RecaptchaWrapper.xcframework/
Binding/RecaptchaWrapper.Swift.iOS/bin/
Binding/RecaptchaWrapper.Swift.iOS/obj/
```
