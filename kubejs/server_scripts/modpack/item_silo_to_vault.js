// Create Logistics: the Create Connected Item Silo is disabled (config/create_connected-common.toml,
// item_silo = false) in favour of Vibrant Vaults' vertical vault. This lets old silos be converted.
ServerEvents.recipes(event => {
  event.shapeless('create_vibrant_vaults:vertical_item_vault', ['create_connected:item_silo'])
    .id('create_logistics:item_silo_to_vertical_vault')
})
