# Review and remove .NET runtimes below a version threshold

**Start with [detection](DotNetRemoval_Detection.ps1) only.** [Remediation](DotNetRemoval_Remediation.ps1) uninstalls matching products. The example cutoff of `8.0.18` is a numeric comparison across major versions. It does not determine support status or vulnerability exposure.

## What gets selected

Both scripts inspect Windows uninstall registry entries for display names beginning with Microsoft ASP.NET Core, Microsoft .NET Runtime, Microsoft .NET Core Runtime or Microsoft Windows Desktop Runtime. They extract a three-part version from the display name and compare it with `$MinimumAllowedVersion`.

For example, an installed 6.x runtime can be selected even if a newer 8.x runtime is present. Applications that depend on the older runtime can stop working. The scripts do not check application dependencies, install replacements or inventory every private runtime.

## Pilot and verify

1. Review `$TargetProducts` and `$MinimumAllowedVersion` in **both** files. Keep the settings identical. Narrow the selection before deployment if only one release family is in scope.
2. Run detection as SYSTEM in 64-bit PowerShell. Inspect `Detect_DotNet_EoL.log` in `C:\ProgramData\Microsoft\IntuneManagementExtension\Logs`. Exit 1 indicates matches.
3. Confirm dependencies with application owners. Keep approved installers for recovery and test the registered uninstall commands and silent switches. Validate MSI entries carefully because a maintenance command may not uninstall a product.
4. Only after testing, add the matching remediation to the [Intune package](../Readme.md#deploy-a-pilot). It invokes registered uninstall strings with additional silent flags.
5. Check `Remediate_DotNet_EoL.log` in the same folder. Rerun detection, compare installed products and launch dependent applications. The final exit code does not verify each uninstall. If needed, stop the assignment and reinstall the required runtime.

[Microsoft .NET support policy](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core)
