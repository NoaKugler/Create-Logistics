// The pack name in the window title and in the branding lines on the title/F3 screen
// ("All The Mods 10 v6.2") comes from AllTheTweaks, not from a config file:
// com.thevortex.allthetweaks.config.cfgMain hardcodes DISPLAY per pack mode, and the
// TitleWin / NameBrandsOnly client mixins stamp "<DISPLAY> v<version>" onto both places.
// The version half already follows modpackVersion in config/bcc-common.toml; this
// overwrites the name half before the branding list and the window title are built.
// Cosmetic only - if the field ever moves, the warning below is the whole fallout.

let PACK_DISPLAY_NAME = "Create Logistics"

StartupEvents.postInit(event => {
  if (!Platform.isLoaded("allthetweaks")) return

  try {
    let $AllTheTweaks = Java.loadClass("com.thevortex.allthetweaks.AllTheTweaks")
    $AllTheTweaks.DISPLAY = PACK_DISPLAY_NAME
    console.info("Pack branding set to: " + $AllTheTweaks.DISPLAY)
  } catch (err) {
    console.warn("Could not rename the AllTheTweaks pack branding: " + err)
  }
})
