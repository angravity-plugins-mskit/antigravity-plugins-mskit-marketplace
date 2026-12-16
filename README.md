# antigravity-plugins-mskit-marketplace

An [Antigravity](https://antigravity.google/) plugin marketplace catalog for the `angravity-plugins-mskit` plugin family (trade, ima, seedream).

This is a thin catalog: the manifest lives in this repository and each plugin is fetched from its own GitHub repository, so plugins keep their own version history and release cadence.

## Layout

```
.
├── marketplace.json   # catalog manifest: {name, description, plugins[]}
├── meta.json          # {"lastModified": "<RFC 1123 GMT>"}
├── plugins/           # plugin cache dir (empty in the catalog repo)
├── README.md
└── LICENSE
```

## Install a plugin from this family

Antigravity installs plugins directly from a repository URL. From the CLI:

```bash
agy plugin install https://github.com/angravity-plugins-mskit/antigravity-plugins-mskit-trade.git
```

Or in the Antigravity App: **Customizations > Marketplace**, then add the plugin by its repository URL. Installed plugins sync automatically between the App and the CLI.

```bash
agy plugin list --json                       # list installed plugins and discovered components
agy plugin validate --strict ./my-plugin     # validate a local plugin directory
```

## Catalog

| Plugin | Display name | Version | Repository |
| --- | --- | --- | --- |
| `mskit-trade` | TradeKit | 2.1.1 | `angravity-plugins-mskit/antigravity-plugins-mskit-trade` |
| `mskit-ima` | ImaKit | 1.4.2 | `angravity-plugins-mskit/antigravity-plugins-mskit-ima` |
| `mskit-seedream` | SeedreamKit | 4.4.0 | `angravity-plugins-mskit/antigravity-plugins-mskit-seedream` |

Each `plugins[]` entry mirrors the plugin's own `plugin.json` fields (`name`, `displayName`, `version`, `description`, `logo`, `suggestedPrompts`, `author`, `homepage`, `repository`, `license`, `keywords`) and adds a `source` object that tells Antigravity where to fetch the plugin.

## Add a plugin to this catalog

1. Publish the plugin to its own GitHub repository with a root `plugin.json` manifest (Antigravity schema).
2. Append an entry to `plugins[]` in the root `marketplace.json`:

   ```json
   {
     "name": "my-plugin",
     "displayName": "My Plugin",
     "version": "1.0.0",
     "description": "What the plugin does.",
     "source": {
       "type": "git",
       "url": "https://github.com/angravity-plugins-mskit/my-plugin.git",
       "ref": "main"
     }
   }
   ```

3. Update `meta.json` `lastModified` to the current RFC 1123 GMT timestamp.
4. Add a row to the catalog table above, then commit and push.

## Notes

- The catalog `name` and each plugin's `name` must be unique and stable; keep them in kebab-case.
- An entry's `name` should match the plugin's `name` in its root `plugin.json`.
- `source.type` is `git` here, pointing at each plugin's repository with `ref: main`. Google's own official/partner catalogs use `source.type: archive` pointing at versioned ZIP bundles with a `sha256`; a self-hosted catalog cannot be submitted through Google's partner form, so git sources are used for distribution. **Verify with your Antigravity client version that `git` sources are supported** — if not, install plugins directly via `agy plugin install <repo-url>`.
- Antigravity namespaces bundled MCP servers as `<plugin-name>_<server-key>`, so keep server keys short.

## License

MIT — see [LICENSE](./LICENSE).
