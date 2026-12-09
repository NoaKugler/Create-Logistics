// Silktouch item removal: hide alltheores:platinum_ore_hammer from recipe viewers (EMI, JEI, REI).
// Generated from tweaks/items/alltheores/platinum_ore_hammer.json. Do not edit: Silktouch rewrites this file. Change it in Silktouch's Recipes tab.
RecipeViewerEvents.removeEntriesCompletely('item', event => {
  event.remove("alltheores:platinum_ore_hammer")
})
