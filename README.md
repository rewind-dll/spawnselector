# Spawn Selector

A modern cinematic spawn selector for ESX featuring dynamic camera flyovers, customizable spawn locations, last-location support, and full compatibility with `esx_multicharacter` and `esx_identity`.

Designed to create a polished first impression with a premium UI while remaining lightweight and optimized for production servers.

---

## Features

* Cinematic camera flyovers and smooth transitions
* Dynamic spawn location previews
* Last location spawn support
* Custom configurable spawn points
* Job and faction restricted spawns
* Full `esx_multicharacter` support
* Full `esx_identity` support
* Responsive modern NUI
* Keyboard and controller navigation
* Safe spawn protection handling
* Lightweight and optimized
* Easy configuration system
* oxmysql integration for player data

---

## Framework Support

| Framework | Supported |
| --------- | --------- |
| ESX       | ✅         |

---

## Dependencies

* `es_extended`
* `esx_multicharacter`
* `esx_identity`
* `oxmysql`

---

## Installation

### 1. Download the Resource

Place the resource into your server resources folder.

```bash
resources/[standalone]/advanced-spawnselector
```

---

### 2. Import SQL

Import the included SQL file into your database if required.

---

### 3. Ensure Dependencies

Make sure these resources start before the spawn selector:

```cfg
ensure oxmysql
ensure es_extended
ensure esx_identity
ensure esx_multicharacter
ensure spawnselector
```

---

## Configuration

All spawn locations can be configured inside:

```lua
config.lua
```

Example spawn configuration:

```lua
{
    label = "Legion Square",
    coords = vector4(215.76, -810.12, 30.73, 340.0),

    camera = {
        coords = vector3(220.0, -805.0, 35.0),
        rotation = vector3(-15.0, 0.0, 160.0),
        fov = 55.0
    },

    image = "legion.png",

    jobs = nil
}
```

---

## Character System Support

This resource is fully compatible with:

* `esx_multicharacter`
* `esx_identity`

Including:

* Character creation flow
* Character switching
* Relogging
* First-time joins
* Existing characters

---

## UI

The UI is designed to feel modern and immersive with:

* Smooth animations
* Hover effects
* Cinematic transitions
* Responsive scaling
* Keyboard/controller support

---

## Performance

The resource was built with optimization in mind:

* Minimal idle resource usage
* Efficient camera handling
* Lightweight NUI
* Clean client/server structure

---

## Preview

### Screenshot

[https://media.discordapp.net/attachments/1478502708372701302/1506050609839739091/image.png?ex=6a0cda6e&is=6a0b88ee&hm=229573b3b243518a377e773f9e560ea874491f3188a27480c555e61cca1b08b3&=&format=webp&quality=lossless&width=2246&height=1264](https://media.discordapp.net/attachments/1478502708372701302/1506050609839739091/image.png?ex=6a0cda6e&is=6a0b88ee&hm=229573b3b243518a377e773f9e560ea874491f3188a27480c555e61cca1b08b3&=&format=webp&quality=lossless&width=2246&height=1264)

### Video Preview

[https://cdn.discordapp.com/attachments/1478502708372701302/1506051774941761717/Video_Project_8.mp4?ex=6a0cdb84&is=6a0b8a04&hm=b6934ac58e60c737ee24118658b1e1e24f29c9c18cbe47cecab224e51d80fab4&](https://cdn.discordapp.com/attachments/1478502708372701302/1506051774941761717/Video_Project_8.mp4?ex=6a0cdb84&is=6a0b8a04&hm=b6934ac58e60c737ee24118658b1e1e24f29c9c18cbe47cecab224e51d80fab4&)
