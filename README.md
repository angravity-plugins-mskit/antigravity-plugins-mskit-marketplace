# MS&Kit Antigravity marketplace

The public catalog in [marketplace.json](marketplace.json) provides versioned ZIP bundles and SHA-256 checksums for TradeKit and ImaKit. Each ZIP contains plugin.json at its root. The adjacent PNG is the catalog icon.

## Build and publish

1. Check out antigravity-plugins-mskit-trade and antigravity-plugins-mskit-ima beside this repository. Use clean release checkouts. The builder reads working tree bytes for tracked plugin files, including local edits. Stage any new component files first.
2. Update each changed plugin version and run agy plugin validate --strict in its directory.
3. Run the following from this repository with PowerShell 7.2+ and Git.

   ~~~powershell
   ./build.ps1
   ~~~

4. Review the generated files. Publish the plugin changes, then commit archives/, marketplace.json and meta.json together on the marketplace main branch. Keep older bundles available for cached catalogs. Verify each published download against source.sha256 before announcing the release.

The default workbench endpoint is http://localhost/mcp. See each plugin README for configuration.

Seedream is excluded until its Antigravity source is available. Its previous entry is preserved in pending-seedream.json. Add the verified checkout to the build list before republishing it.
