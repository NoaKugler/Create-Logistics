// Create Logistics: items removed from the pack (recipes removed server-side) are hidden from EMI.
RecipeViewerEvents.removeEntriesCompletely('item', event => {
  event.remove('create_sa:vault_component')
})
