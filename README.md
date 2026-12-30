# AstroControlTower

Launch clearance, in PowerShell: from who is arriving, and what the space weather is.

This is a test module for [ModuleForge](https://github.com/adrian-andersson/ModuleForge). Everything it depends on comes from private feeds, and only its build tools from PSGallery.

| Command | Does |
|-|-|
| `Get-CTClearance` | Decides whether a visitor is cleared to land, from their home planet and the weather, with every reason if not |
| `Get-CTWeather` | Gets the space weather at a landing site, from AstroWeather |
| `Get-CTAmbassador` | Gets who is arriving and how they introduce themselves, from AstroCmdletsAZD |
| `Request-CTLanding` | Requests clearance for an ambassador to land, using all three |

## Its feeds

AstroWeather comes from GitHub Packages and AstroCmdletsAZD from Azure Artifacts, as [BuildRepositories.psd1](BuildRepositories.psd1) declares. Each needs a read-only token, in the repository's secrets: `MF_FEED_TOKEN_1` for GitHub, which also reads ModuleForge, and `MF_FEED_TOKEN_2` for Azure Artifacts. The unit tests use stand-ins for both modules. They're still saved from their feeds before each Pester run, as `testDependencies` is `All`, which checks where each came from.

## Its repository policy

`Strict`: only the build tools come from PSGallery, where every other module came from is checked before any of it runs, and a module that arrives while the build test runs fails it.

## Working on it

See [CONVENTIONS.md](CONVENTIONS.md).
