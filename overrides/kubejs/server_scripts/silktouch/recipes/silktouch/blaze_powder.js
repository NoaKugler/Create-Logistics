// Silktouch recipe tweak: add silktouch:blaze_powder
// Generated from tweaks/recipes/silktouch/blaze_powder.json. Do not edit: Silktouch rewrites this file. Change it in Silktouch's Items tab.
ServerEvents.recipes(event => {
  event.custom({
    "ingredients": [
      {
        "item": "minecraft:magma_block"
      }
    ],
    "processing_time": 100,
    "results": [
      {
        "count": 4,
        "id": "minecraft:blaze_powder"
      }
    ],
    "type": "create:crushing"
  }).id("silktouch:blaze_powder")
})
