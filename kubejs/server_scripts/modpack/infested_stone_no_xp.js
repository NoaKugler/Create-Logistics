// Create Logistics: Create Enchantment Industry's compacting recipe turns 4 infested stone into
// stone bricks plus a Nugget of Experience. Keep the stone bricks, drop the free XP.
ServerEvents.recipes(event => {
  event.remove({ id: 'create_enchantment_industry:compacting/infested_stone' })
  event.custom({
    type: 'create:compacting',
    ingredients: [
      { item: 'minecraft:infested_stone' },
      { item: 'minecraft:infested_stone' },
      { item: 'minecraft:infested_stone' },
      { item: 'minecraft:infested_stone' }
    ],
    results: [{ id: 'minecraft:stone_bricks' }]
  }).id('modpack:compacting/infested_stone')
})
