# Downstream changes

## Openbox autostart path (kasmvnc 1.5.2)

`start.sh` now seeds `/defaults/autostart` and `/defaults/menu.xml` into `${XDG_CONFIG_HOME}/openbox`, which is `/config/openbox` because the base image sets `XDG_CONFIG_HOME=/config`. openbox reads its autostart from there. The old seed path, `/config/.config/openbox`, was never read, so the app in a downstream image's `/defaults/autostart` did not start.

Downstream images that only ship `/defaults/autostart` need no change. They pick up the fix when they move to a kasmvnc 1.5.2 digest that contains it.

Cleanups made in the same PR:

| Downstream container | Change |
| --- | --- |
| `apps/freetube/start.sh` | Dropped the block that seeds `/config/.config/openbox/autostart`, which openbox does not read. The base now seeds `/defaults/autostart` into `/config/openbox`. |
| `apps/gridcoinwalletgui/start.sh`, `apps/gridcoinwalletgui/defaults/autostart` | Updated the comments: the base seeds `/config/openbox/autostart`, not `/config/.config/openbox/autostart`. |

Users who edited `/config/.config/openbox/autostart` must move their changes to `/config/openbox/autostart`.
