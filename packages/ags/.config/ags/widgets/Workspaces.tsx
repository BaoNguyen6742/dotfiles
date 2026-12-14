import { createComputed, For } from "ags"
import { execAsync } from "ags/process"
import { parkingWorkspace, useHyprlandState } from "../helpers/hyprland"

export function Workspaces() {
  const { workspaces: shown, parkedApps, focused } = useHyprlandState()

  return (
    <box class="workspaces" spacing={2} visible={createComputed(() => shown().length > 0 || parkedApps() > 0)}>
      <For each={shown}>
        {(workspace) => (
          <button
            focusOnClick={false}
            class={focused((active) =>
              active === String(workspace.id) ? "workspace active" : "workspace",
            )}
            tooltipText={`Workspace ${workspace.name}`}
            onClicked={() =>
              execAsync([
                "hyprctl",
                "eval",
                `hl.dispatch(hl.dsp.focus({ workspace = ${workspace.id} }))`,
              ]).catch(console.error)
            }
          >
            <label label={workspace.name} />
          </button>
        )}
      </For>
      <button
        focusOnClick={false}
        visible={parkedApps((count) => count > 0)}
        class={focused((active) => active === parkingWorkspace ? "workspace active" : "workspace")}
        tooltipText={parkedApps((count) => `Parking: ${count} ${count === 1 ? "app" : "apps"}`)}
        onClicked={() =>
          execAsync([
            "hyprctl",
            "eval",
            'require("hypr_lua.Bind.workspace").toggle_parking()',
          ]).catch(console.error)
        }
      >
        <image iconName="folder-symbolic" />
      </button>
    </box>
  )
}

export function ActiveWindow() {
  const { title } = useHyprlandState()

  return (
    <button
      class="active-window"
      tooltipText={title}
      onClicked={() =>
        execAsync(["hyprctl", "dispatch", "cyclenext"]).catch(console.error)
      }
    >
      <label label={title} maxWidthChars={24} ellipsize={3} />
    </button>
  )
}
