fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## Android

### android internal

```sh
[bundle exec] fastlane android internal
```

Sube el bundle a internal testing (release completed)

### android metadata

```sh
[bundle exec] fastlane android metadata
```

Sube la ficha de la tienda (textos e imagenes) sin tocar releases

### android promote_production

```sh
[bundle exec] fastlane android promote_production
```

Promueve la version actual de internal a produccion (a revision)

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
