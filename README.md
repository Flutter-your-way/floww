# floww

## Achievement unlock popup

`AchievementUnlockView.show(context, achievements: [...])` plays a short full-screen unlock for one or more achievements, one after another. The page dims, the badge turns once into the light and lands with confetti, and a “Congratulations!” headline names the badge, praises what was done and rolls up the XP in a small counter that pops when it lands. The praise line comes from `Achievement.praise`, or from the category when an achievement has none. Colours follow the badge's rarity. Tapping the screen skips ahead, and the medal can be flicked or tapped to turn it.

The page underneath is captured as a picture first and stops drawing until the popup closes, so the animation stays smooth.

It is not connected to real achievement progress yet. For now it is played from **Profile → Settings → Test Achievement Popup**, which runs the three samples in `AchievementsData.unlockSamples`.
