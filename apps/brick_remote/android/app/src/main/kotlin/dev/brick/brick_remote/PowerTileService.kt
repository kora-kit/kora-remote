package dev.brick.brick_remote

import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import es.antonborri.home_widget.HomeWidgetBackgroundIntent

class PowerTileService : TileService() {
    override fun onStartListening() {
        qsTile?.apply {
            state = Tile.STATE_INACTIVE
            updateTile()
        }
    }

    override fun onClick() {
        HomeWidgetBackgroundIntent.getBroadcast(this, RemoteControlWidget.press("power_toggle")).send()
    }
}
