# The Primrose Road
A first-person carriage vignette built for Godot 4.4.1 with the Compatibility renderer.

Import project.godot and press F5. The 3D scene, props and sounds are generated in ride.gd when you play. The editor initially shows an empty root.

Drag horizontally or vertically to turn your head. On a phone, use landscape orientation and Godot's default touch-to-mouse emulation. Tap the dialogue choices or use a mouse. You can spend 50 of your 80 gold on Iris, shop in town, or go straight home. Choose Again at the castle to start fresh.

## Meadow stop

The coach slows to a crawl near Iris. Tap Stop here, then tap the gold handle on the carriage door. Walk back with the joystick or choose Approach Iris. You can also ask the coachman to Drive back before getting out. You can stroke or buy her once you get close. You can walk all the way around the team. To board, face the open door and walk straight onto the wooden steps.

## Inside the carriage

Swipe in the direction you want to look. Turn right from the starting view to see the coachman and the pair of horses through the front window. Tap Stand up and drag the circle on the left to walk. Use a second finger to turn at the same time. On desktop use WASD after standing up. Sit down returns you to the window.

Buy Iris to have her trot alongside you through the rest of the ride. Tap Iris to turn back toward her. She stays in the meadow if you pass her by.

## The royal bridge

The carriage crosses the bridge, passes through the opening gates and stops in the fountain court. Swipe to take over the view at any time. Choose Find door to look at the handle, then tap it to explore the courtyard. Walk up the steps to board again. ## Exploring the castle

Walk up the broad carpeted stairs and tap the double doors. Continue into the great hall. The room buttons turn your view toward a doorway or landmark. Use the joystick or WASD to walk there.

The left doorway leads to the princess’s bedroom. Tap the wardrobe or choose Change dress to see the mirror preview. Select Rose, Jade, Sapphire or Lilac and press Done. This choice lasts for the current ride. The right doorway leads to the library, where you can read the open book. Walk straight through the hall to see the throne, or back down the steps to return to the coach. Purchases last one ride.

Run the route tests from this directory with Godot on your PATH.

    godot --headless --script test.gd

## Licence

The Primrose Road, including its scripts, scene, procedural artwork and sounds, is licensed under the GNU General Public License version 3 only (GPL-3.0-only). See [LICENSE](LICENSE) for the full terms. This game comes without any warranty.

Godot Engine is separately licensed under the [MIT licence](https://godotengine.org/license/).

## Android release

Use Godot 4.4.1 with the matching Android release template and Android SDK configured. Run these commands in this directory with Godot and Android build tools on PATH. Supply your own signing keystore and alias.

    godot --headless --import
    godot --headless --export-release Android ../unsigned.apk
    zipalign -f -P 16 4 ../unsigned.apk ../aligned.apk
    apksigner sign --ks YOUR_KEYSTORE --ks-key-alias YOUR_ALIAS --out ../Primrose-Road.apk ../aligned.apk
    apksigner verify --verbose ../Primrose-Road.apk

The Android package uses the unmodified Godot 4.4.1 release template. See NOTICE.txt for the engine licence and https://github.com/godotengine/godot/tree/4.4.1-stable for its source.
