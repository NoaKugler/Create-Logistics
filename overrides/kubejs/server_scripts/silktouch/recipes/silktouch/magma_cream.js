// Silktouch recipe tweak: add silktouch:magma_cream
// Generated from tweaks/recipes/silktouch/magma_cream.json. Do not edit: Silktouch rewrites this file. Change it in Silktouch's Items tab.
ServerEvents.recipes(event => {
  event.custom({
    "ingredients": [
      {
        "amount": 250,
        "fluid": "minecraft:lava",
        "type": "neoforge:single"
      },
      {
        "item": "minecraft:slime_ball"
      }
    ],
    "results": [
      {
        "id": "minecraft:magma_cream"
      }
    ],
    "type": "create:filling"
  }).id("silktouch:magma_cream")
})
