# Simple Fast Start

Fast start mod for Fallout 4 that prioritizes simplicity and compatibility.
After creating your character and waiting for other mods to initialize,
you get a choice to fast-forward to where you get out of the cryopod
and the game actually starts.

![thumbnail](docs/thumb.png)

## Walkthrough

<table>
<tbody>
<tr>
<td width="20000px" valign="top">

### 1. Create your character

The opening mirror scene and character creation play out as usual.

> [!TIP]
> [Silent and Immediate Character Creation] can remove the mirror dialogue scene.

[Silent and Immediate Character Creation]: https://www.nexusmods.com/fallout4/mods/43147

</td>
<td width="10000px"><img src="docs/looksmenu.png"></td>
</tr>
<tr>
<tr>
<td valign="top">

### 2. Wait for your other mods to initialize

If you're using mods that need to initialize before Vault 111,
wait for that to happen before leaving the bathroom.

</td>
<td><img src="docs/bathroom.png"></td>
</tr>
<tr>
<td valign="top">

### 3. Walk into the kitchen to trigger fast start

This advances the vanilla intro quest to where fast start kicks in.

</td>
<td><img src="docs/kitchen.png"></td>
</tr>
<tr>
<td valign="top">

### 4. Choose fast start mode

A message box pops up asking if you want to skip the intro.
**Yes** and **No** are self-explanatory, **Later** lets you continue normally
and activate fast start manually later.
Choose that if another mod requires you do something in pre-war Sanctuary.

> [!TIP]
> If you have [MCM], you can skip this popup by choosing fast start mode there.
> This MCM choice is shared between characters, so you only have to set it once.

[MCM]: https://www.nexusmods.com/fallout4/mods/21497

</td>
<td><img src="docs/prompt.png"></td>
</tr>
<tr>
<td valign="top">

### 5. Drink your coffee to activate fast start

Once you're done with pre-war Sanctuary, activate the coffee cup to begin fast start.
This appears only if you chose **Later** in [step 4](#4-choose-fast-start-mode).

</td>
<td><img src="docs/coffee.png"></td>
</tr>
<tr>
<td valign="top">

### 6. Choose your name and SPECIAL

> [!TIP]
> Use [Default Player Name] if you don't want to type the name every time.

[Default Player Name]: https://www.nexusmods.com/fallout4/mods/112255

</td>
<td><img src="docs/special.png"></td>
</tr>
<tr>
<td valign="top">

### 7. Awaken in Vault 111

The game fades out and fast-forwards to where you get out of the cryopod,
having skipped the rest of pre-war Sanctuary, pre-war Vault 111, and the Kellog scene.
**Out of Time** starts and everything continues normally from here on.

</td>
<td><img src="docs/cryopod.png"></td>
</tr>
</tbody>
</table>

## Compatibility

This mod doesn't edit any vanilla forms and depends only on a few specific stages
of the MQ101 (pre-war intro) quest.
It should be compatible with everything, except for mods that also hijack this quest
(other fast start mods). Edits to pre-war Sanctuary or Vault 111 shouldn't break it.
The **Later** choice won't appear if another mod removes the coffee cup
(that's a feature, not a bug), but everything else works without it.

I can think of only a few potential issues could happen:

1. You activate fast start before your mods finish initializing.
   This is **YOUR** fault and not an issue with this or any other mod.

2. Another mod relies on a MQ101 stage that fast start skips.
   I can't think of any sensible reason why a mod would do this,
   but I might be willing to fix it on my end if there is one.

## Comparison to other fast start mods

Why a new mod when similar ones exist already?

### [SKK Fast Start new game]

- also skips Vault 111

Great mod if that's what you want.

[SKK Fast Start new game]: https://www.nexusmods.com/fallout4/mods/29227

### [MS Fast Start - Skip Sanctuary Prologue]

- shows SPECIAL menu before LooksMenu
- no option to wait in pre-war Sanctuary
- does a bunch of unrelated things; they are optional, but clutter its options menu

Prefer mine unless you actually want the "unrelated things".

[MS Fast Start - Skip Sanctuary Prologue]: https://www.nexusmods.com/fallout4/mods/57101

### [Skip New Game Intro]

[Skip New Game Intro]: https://www.nexusmods.com/fallout4/mods/28562

- prone to conflicts with other mods because it reimplements parts of MQ101

Superseded by mine or [MS Fast Start](#ms-fast-start---skip-sanctuary-prologue).

## Technical explanation

Certain MQ101 stages run important code without which things just won't work.
Rather than to skip these stages, this mod fast-tracks through them,
only waiting for their code to finish before advancing to the next one.
These stages are controlled by the [`StagesToSet`] property, which by default lists:

- 63: Stops Codsworth's "good morning" scene.
  Avoids his voice line being cut off as screen fades to black.
- 400: House door opens and game systems are enabled.
- 405: Disables pre-war interior sound category.
- 900: Moves the Player into post-war cryopod and starts post-war quests.

[`StagesToSet`]: ./Scripts/Source/User/SimpleFastStart.psc
