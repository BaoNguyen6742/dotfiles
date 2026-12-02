import Tray from "gi://AstalTray"
import Gdk from "gi://Gdk?version=4.0"
import Gio from "gi://Gio"
import GLib from "gi://GLib"
import Gtk from "gi://Gtk?version=4.0"
import { createBinding, createComputed, For, onCleanup } from "ags"

const tray = Tray.get_default()

function setupTrayMenu(button: Gtk.MenuButton, item: Tray.TrayItem) {
  const syncActions = () => {
    if (button.get_popover()) button.insert_action_group("dbusmenu", item.actionGroup)
  }
  const actionSignal = item.connect("notify::action-group", syncActions)

  button.set_create_popup_func(() => {
    const model = item.menuModel
    if (!model) return

    const popup = new Gtk.PopoverMenu({ menu_model: model })
    button.set_popover(popup)
    syncActions()
    popup.connect("closed", () => {
      // GTK closes the popover before activating the selected menu action.
      GLib.idle_add(GLib.PRIORITY_DEFAULT_IDLE, () => {
        if (button.get_popover() === popup && !popup.get_visible()) {
          popup.set_menu_model(null)
          button.set_popover(null)
          button.insert_action_group("dbusmenu", null)
        }
        return GLib.SOURCE_REMOVE
      })
    })
  })

  onCleanup(() => {
    item.disconnect(actionSignal)
    button.set_create_popup_func(null)
    const popup = button.get_popover()
    if (popup instanceof Gtk.PopoverMenu) popup.set_menu_model(null)
    button.set_popover(null)
    button.insert_action_group("dbusmenu", null)
  })
}

export default function SystemTray() {
  const items = createBinding(tray, "items")
  const display = Gdk.Display.get_default()
  const iconTheme = display ? Gtk.IconTheme.get_for_display(display) : null

  const trayIcon = (item: Tray.TrayItem) => {
    const name = createBinding(item, "iconName")
    const gicon = createBinding(item, "gicon")

    return createComputed(() => {
      const iconName = name()
      if (!iconName || iconName.includes("/")) return gicon()

      // nm-applet can request a dark full-color icon even when it ships a symbolic variant.
      const symbolicName =
        item.id === "nm-applet" && !iconName.endsWith("-symbolic")
          ? `${iconName}-symbolic`
          : iconName

      // Themed symbolic icons follow the tray's foreground color.
      if (symbolicName.endsWith("-symbolic") && iconTheme?.has_icon(symbolicName)) {
        return Gio.ThemedIcon.new(symbolicName)
      }
      return gicon()
    })
  }

  return (
    <box class="tray" spacing={2} visible={items((value) => value.length > 0)}>
      <For each={items}>
        {(item) => (
          <menubutton
            class="tray-item"
            tooltipMarkup={createBinding(item, "tooltipMarkup")}
            sensitive={createBinding(item, "menuModel")(Boolean)}
            $={(button) => setupTrayMenu(button as Gtk.MenuButton, item)}
          >
            <image gicon={trayIcon(item)} pixelSize={18} />
          </menubutton>
        )}
      </For>
    </box>
  )
}
