// Silktouch item removal: hide alltheores:copper_ore_hammer from recipe viewers (EMI, JEI, REI).
// Generated from tweaks/items/alltheores/copper_ore_hammer.json. Do not edit: Silktouch rewrites this file. Change it in Silktouch's Recipes tab.
RecipeViewerEvents.removeEntriesCompletely('item', event => {
  event.remove("alltheores:copper_ore_hammer")
})
