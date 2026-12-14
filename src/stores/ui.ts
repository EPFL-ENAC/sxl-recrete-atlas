import type { Map as MapLibreMap } from 'maplibre-gl'
import { defineStore } from 'pinia'
import { ref, shallowRef } from 'vue'

export const useUiStore = defineStore('ui', () => {
  // State
  const drawerRail = ref(true)
  const resetMapTrigger = ref(0)
  // shallowRef: the map instance must not become a deep reactive proxy.
  const mapInstance = shallowRef<MapLibreMap | null>(null)

  // Actions
  function toggleDrawerRail() {
    drawerRail.value = !drawerRail.value
  }

  function setDrawerRail(value: boolean) {
    drawerRail.value = value
  }

  function resetMap() {
    resetMapTrigger.value++
  }

  function setMap(map: MapLibreMap): void {
    // You can store the map instance in the store if needed
    // For example: this.mapInstance = map
    console.log('Map instance set in UI store:', map)
    mapInstance.value = map
  }

  // Return state and actions
  function getMap(): MapLibreMap | null {
    // Return the map instance if stored
    return mapInstance.value
  }

  return {
    drawerRail,
    resetMapTrigger,
    toggleDrawerRail,
    setDrawerRail,
    resetMap,
    setMap,
    getMap
  }
})
