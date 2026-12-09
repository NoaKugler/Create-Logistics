// Create Logistics: Create Stuff 'N Additions' Vault Component (the Brass Drone's storage module)
// is removed. Its shapeless recipe also clashed with a plain Item Vault in the crafting grid.
// The reverse recipe (component -> Item Vault) is kept so leftover components can be turned back.
ServerEvents.recipes(event => {
  event.remove({ id: 'create_sa:vault_component_recipe' })
})
