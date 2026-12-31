# floww

## Achievement unlock popup

`AchievementUnlockView.show(context, achievements: [...])` plays a short full-screen unlock for one or more achievements, one after another. The page dims, the badge turns once into the light and lands with confetti, and a “Congratulations!” headline names the badge, praises what was done and rolls up the XP in a small counter that pops when it lands. The praise line comes from `Achievement.praise`, or from the category when an achievement has none. Colours follow the badge's rarity. Tapping the screen skips ahead, and the medal can be flicked or tapped to turn it.

The page underneath is captured as a picture first and stops drawing until the popup closes, so the animation stays smooth.

It is not connected to real achievement progress yet. For now it is played from **Profile → Settings → Test Achievement Popup**, which runs the three samples in `AchievementsData.unlockSamples`.

## Workout content from the admin panel

Gym, calisthenics, yoga and challenge content ships inside the app, and Floww Admin can change it live. The edits are stored in Firestore under `training_content/{gym|calisthenics|yoga|shared}`. `lib/core/training_content/` listens to those documents and applies the edits when a catalog is read, so an open screen updates by itself. Without a connection the app uses the last edits it received, or the shipped content if there are none.

After an edit, the upcoming workouts of an active fixed program are rebuilt. Workouts the user has started, finished, moved or adjusted stay as they are. Plans built by WAVE and custom programs are never changed.

## Exercise videos

Exercise demo videos come from the `exerciseVideo` Cloud Function. It checks each request against admin controls in Firestore (`video_slots`, `video_config/global`, `video_config/policy`, `users/{uid}.videoAccess`) before matching on ymove.

- The app sends `kind` and `queries`. From this build on it also sends `exerciseId` and `surface` (`active_workout`, `exercise_library`, `yoga_class`, `yoga_lesson`). Older builds send only `kind` and `queries` and behave as before.
- A response may be `locked`, with a `reason` of `plan` or `limit`. For `plan` the app shows the poster with an upgrade prompt; for `limit` it shows a daily-limit note. Locked responses are never cached. `disabled` is treated as no video.
- Results are cached on the device under `exercise_video_cache_v2`: videos until their URL expires, misses for 7 days.

### Exporting the exercise catalog

The admin console's Videos → Settings → Sync catalog reads `build/video_catalog.json`, which lists every gym, calisthenics and yoga exercise the app knows. The exporter needs the Flutter engine, so it runs as a test:

```sh
flutter test tool/export_video_catalog.dart
```
