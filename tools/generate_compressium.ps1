$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$behaviorPack = Join-Path $repoRoot "behavior_pack"
$resourcePack = Join-Path $repoRoot "resource_pack"
$namespace = "wmcmcemogdkchjysb"
$version = @(1, 0, 9)
$formatVersion = "1.21.40"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Write-TextFile {
    param([string]$Path, [string]$Content)
    $parent = Split-Path -Parent $Path
    if ($parent) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

function Write-JsonFile {
    param([string]$Path, [object]$Value)
    Write-TextFile -Path $Path -Content (($Value | ConvertTo-Json -Depth 100) + "`n")
}

$materials = @(
    [pscustomobject]@{ Category = "stone"; Id = "stone"; Base = "minecraft:stone"; Texture = "stone"; Sound = "stone"; Zh = "石头"; En = "Stone" },
    [pscustomobject]@{ Category = "stone"; Id = "cobblestone"; Base = "minecraft:cobblestone"; Texture = "cobblestone"; Sound = "stone"; Zh = "圆石"; En = "Cobblestone" },
    [pscustomobject]@{ Category = "stone"; Id = "deepslate"; Base = "minecraft:deepslate"; Texture = "deepslate"; Sound = "stone"; Zh = "深板岩"; En = "Deepslate" },
    [pscustomobject]@{ Category = "stone"; Id = "cobbled_deepslate"; Base = "minecraft:cobbled_deepslate"; Texture = "cobbled_deepslate"; Sound = "stone"; Zh = "深板岩圆石"; En = "Cobbled Deepslate" },
    [pscustomobject]@{ Category = "stone"; Id = "gravel"; Base = "minecraft:gravel"; Texture = "gravel"; Sound = "gravel"; Zh = "砂砾"; En = "Gravel" },
    [pscustomobject]@{ Category = "stone"; Id = "sand"; Base = "minecraft:sand"; Texture = "sand"; Sound = "sand"; Zh = "沙子"; En = "Sand" },
    [pscustomobject]@{ Category = "earth"; Id = "dirt"; Base = "minecraft:dirt"; Texture = "dirt"; Sound = "grass"; Zh = "泥土"; En = "Dirt" },
    [pscustomobject]@{ Category = "earth"; Id = "clay"; Base = "minecraft:clay"; Texture = "clay"; Sound = "stone"; Zh = "黏土块"; En = "Clay" },
    [pscustomobject]@{ Category = "minerals"; Id = "coal"; Base = "minecraft:coal_block"; Texture = "coal_block"; Sound = "stone"; Zh = "煤炭块"; En = "Coal Block" },
    [pscustomobject]@{ Category = "minerals"; Id = "copper"; Base = "minecraft:copper_block"; Texture = "copper_block"; Sound = "stone"; Zh = "铜块"; En = "Copper Block" },
    [pscustomobject]@{ Category = "minerals"; Id = "iron"; Base = "minecraft:iron_block"; Texture = "iron_block"; Sound = "stone"; Zh = "铁块"; En = "Iron Block" },
    [pscustomobject]@{ Category = "minerals"; Id = "gold"; Base = "minecraft:gold_block"; Texture = "gold_block"; Sound = "stone"; Zh = "金块"; En = "Gold Block" },
    [pscustomobject]@{ Category = "minerals"; Id = "lapis"; Base = "minecraft:lapis_block"; Texture = "lapis_block"; Sound = "stone"; Zh = "青金石块"; En = "Lapis Lazuli Block" },
    [pscustomobject]@{ Category = "minerals"; Id = "redstone"; Base = "minecraft:redstone_block"; Texture = "redstone_block"; Sound = "stone"; Zh = "红石块"; En = "Redstone Block" },
    [pscustomobject]@{ Category = "minerals"; Id = "diamond"; Base = "minecraft:diamond_block"; Texture = "diamond_block"; Sound = "stone"; Zh = "钻石块"; En = "Diamond Block" },
    [pscustomobject]@{ Category = "minerals"; Id = "emerald"; Base = "minecraft:emerald_block"; Texture = "emerald_block"; Sound = "stone"; Zh = "绿宝石块"; En = "Emerald Block" },
    [pscustomobject]@{ Category = "minerals"; Id = "netherite"; Base = "minecraft:netherite_block"; Texture = "netherite_block"; Sound = "stone"; Zh = "下界合金块"; En = "Netherite Block" },
    [pscustomobject]@{ Category = "nether"; Id = "netherrack"; Base = "minecraft:netherrack"; Texture = "netherrack"; Sound = "stone"; Zh = "下界岩"; En = "Netherrack" },
    [pscustomobject]@{ Category = "nether"; Id = "quartz"; Base = "minecraft:quartz_block"; Texture = "quartz_block_side"; Sound = "stone"; Zh = "石英块"; En = "Quartz Block" },
    [pscustomobject]@{ Category = "end"; Id = "end_stone"; Base = "minecraft:end_stone"; Texture = "end_stone"; Sound = "stone"; Zh = "末地石"; En = "End Stone" }
)
$materialNamesZh = ($materials | ForEach-Object { $_.Zh }) -join "、"
$materialNamesEn = ($materials | ForEach-Object { $_.En }) -join ", "

$categoryLabels = @{
    stone = @{ Zh = "石材"; En = "Stone" }
    earth = @{ Zh = "土质"; En = "Earth" }
    minerals = @{ Zh = "矿物"; En = "Minerals" }
    nether = @{ Zh = "下界"; En = "Nether" }
    end = @{ Zh = "末地"; En = "End" }
}
$categoryOrder = @("stone", "earth", "minerals", "nether", "end")

$behaviorManifest = [ordered]@{
    format_version = 2
    header = [ordered]@{
        description = "Compressium-style 9-tier compression blocks. Supported materials: $materialNamesEn."
        min_engine_version = @(1, 21, 40)
        name = "Compressium Style - Behavior"
        uuid = "47c42ab0-d6d6-4528-91dc-076b5710fd4c"
        version = $version
    }
    modules = @([ordered]@{ type = "data"; uuid = "f8304766-9b9e-4360-8b3f-32caed8d9b70"; version = $version })
    dependencies = @([ordered]@{ uuid = "711325d9-350c-4337-bc30-736d330c5525"; version = $version })
}
$resourceManifest = [ordered]@{
    format_version = 2
    header = [ordered]@{
        description = "Textures and localized names for 9-tier compression blocks. Supported materials: $materialNamesEn."
        min_engine_version = @(1, 21, 40)
        name = "Compressium Style - Resources"
        uuid = "711325d9-350c-4337-bc30-736d330c5525"
        version = $version
    }
    modules = @([ordered]@{ type = "resources"; uuid = "30e9363b-e4c1-4ee1-a4bb-eb7a38012286"; version = $version })
}
Write-JsonFile -Path (Join-Path $behaviorPack "manifest.json") -Value $behaviorManifest
Write-JsonFile -Path (Join-Path $resourcePack "manifest.json") -Value $resourceManifest

function New-GeometryCube {
    param(
        [string]$MaterialInstance,
        [object[]]$Origin,
        [object[]]$Size,
        [object[]]$UvSize
    )

    $faces = [ordered]@{}
    foreach ($face in @("north", "south", "west", "east", "up", "down")) {
        $faces[$face] = [ordered]@{
            uv = @(0, 0)
            uv_size = $UvSize
            material_instance = $MaterialInstance
        }
    }
    return [ordered]@{
        origin = $Origin
        size = $Size
        uv = $faces
    }
}

$fullBlockGeometry = [ordered]@{
    format_version = "1.21.0"
    "minecraft:geometry" = @([ordered]@{
        description = [ordered]@{
            identifier = "geometry.full_block"
            texture_width = 32
            texture_height = 32
            visible_bounds_width = 2.0
            visible_bounds_height = 2.0
            visible_bounds_offset = @(0, 0.5, 0)
        }
        bones = @(
            [ordered]@{
                name = "base"
                pivot = @(0, 0, 0)
                cubes = @(New-GeometryCube -MaterialInstance "base" -Origin @(-8, 0, -8) -Size @(16, 16, 16) -UvSize @(32, 32))
            }
        )
    })
}
Write-JsonFile -Path (Join-Path $resourcePack "models\blocks\full_block.geo.json") -Value $fullBlockGeometry

$terrainTexture = [ordered]@{
    resource_pack_name = "compressium_style"
    texture_name = "atlas.terrain"
    padding = 8
    num_mip_levels = 4
    texture_data = [ordered]@{}
}
$baseTextureDirectory = Join-Path $resourcePack "textures\blocks"
$baseTextureUrlRoot = "https://raw.githubusercontent.com/InventivetalentDev/minecraft-assets/1.21.4/assets/minecraft/textures/block"
New-Item -ItemType Directory -Force -Path $baseTextureDirectory | Out-Null
$layerTextureDirectory = Join-Path $resourcePack "textures\blocks\compressium"
New-Item -ItemType Directory -Force -Path $layerTextureDirectory | Out-Null
$downloadHeaders = @{ "User-Agent" = "Codex" }
foreach ($textureName in ($materials | ForEach-Object { $_.Texture } | Sort-Object -Unique)) {
    $basePath = Join-Path $baseTextureDirectory "$textureName.png"
    if (-not (Test-Path -LiteralPath $basePath)) {
        $baseUrl = "$baseTextureUrlRoot/$textureName.png"
        Invoke-WebRequest -UseBasicParsing -Headers $downloadHeaders -Uri $baseUrl -OutFile $basePath
    }
}
foreach ($tier in 1..9) {
    $layerPath = Join-Path $layerTextureDirectory "layer_$tier.png"
    if (-not (Test-Path -LiteralPath $layerPath)) {
        $layerUrl = "https://raw.githubusercontent.com/nanite/Compressium/26.1/src/main/resources/assets/compressium/textures/block/layer_$tier.png"
        Invoke-WebRequest -UseBasicParsing -Headers $downloadHeaders -Uri $layerUrl -OutFile $layerPath
    }
}

Add-Type -AssemblyName System.Drawing
$badgeTextureDirectory = Join-Path $resourcePack "textures\ui\compressium"
New-Item -ItemType Directory -Force -Path $badgeTextureDirectory | Out-Null

function New-LevelBadgeTexture {
    param(
        [int]$Tier,
        [string]$OutputPath
    )

    $glyphs = @{
        1 = @("010", "110", "010", "010", "111")
        2 = @("110", "001", "010", "100", "111")
        3 = @("110", "001", "010", "001", "110")
        4 = @("101", "101", "111", "001", "001")
        5 = @("111", "100", "110", "001", "110")
        6 = @("011", "100", "111", "101", "111")
        7 = @("111", "001", "010", "010", "010")
        8 = @("111", "101", "111", "101", "111")
        9 = @("111", "101", "111", "001", "110")
    }
    $bitmap = New-Object System.Drawing.Bitmap(32, 32, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    try {
        for ($y = 0; $y -lt 32; $y++) {
            for ($x = 0; $x -lt 32; $x++) {
                $bitmap.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(0, 0, 0, 0))
            }
        }

        # A separate UI-only badge. It is never composited into terrain textures.
        for ($y = 20; $y -lt 32; $y++) {
            for ($x = 0; $x -lt 12; $x++) {
                $edge = ($x -eq 0 -or $y -eq 20 -or $x -eq 11 -or $y -eq 31)
                $color = if ($edge) {
                    [System.Drawing.Color]::FromArgb(255, 255, 255, 255)
                } else {
                    [System.Drawing.Color]::FromArgb(230, 18, 18, 18)
                }
                $bitmap.SetPixel($x, $y, $color)
            }
        }

        $glyph = $glyphs[$Tier]
        for ($row = 0; $row -lt 5; $row++) {
            for ($column = 0; $column -lt 3; $column++) {
                if ($glyph[$row][$column] -eq '1') {
                    for ($yy = 0; $yy -lt 2; $yy++) {
                        for ($xx = 0; $xx -lt 2; $xx++) {
                            $bitmap.SetPixel(3 + ($column * 2) + $xx, 21 + ($row * 2) + $yy, [System.Drawing.Color]::FromArgb(255, 255, 215, 70))
                        }
                    }
                }
            }
        }
        $bitmap.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $bitmap.Dispose()
    }
}

foreach ($tier in 1..9) {
    New-LevelBadgeTexture -Tier $tier -OutputPath (Join-Path $badgeTextureDirectory "badge_$tier.png")
}

function New-CompositeTexture {
    param(
        [string]$BasePath,
        [string]$OverlayPath,
        [string]$OutputPath
    )

    $base = [System.Drawing.Bitmap]::FromFile($BasePath)
    $overlay = [System.Drawing.Bitmap]::FromFile($OverlayPath)
    $composite = New-Object System.Drawing.Bitmap(32, 32, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    try {
        for ($y = 0; $y -lt 32; $y++) {
            for ($x = 0; $x -lt 32; $x++) {
                $basePixel = $base.GetPixel([Math]::Min($base.Width - 1, [Math]::Floor($x * $base.Width / 32)), [Math]::Min($base.Height - 1, [Math]::Floor($y * $base.Height / 32)))
                $overlayPixel = $overlay.GetPixel($x, $y)
                $alpha = $overlayPixel.A
                $r = [Math]::Round(($basePixel.R * (255 - $alpha) + $overlayPixel.R * $alpha) / 255)
                $g = [Math]::Round(($basePixel.G * (255 - $alpha) + $overlayPixel.G * $alpha) / 255)
                $b = [Math]::Round(($basePixel.B * (255 - $alpha) + $overlayPixel.B * $alpha) / 255)
                $composite.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(255, $r, $g, $b))
            }
        }
        $composite.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $composite.Dispose()
        $overlay.Dispose()
        $base.Dispose()
    }
}

foreach ($material in $materials) {
    $basePath = Join-Path $baseTextureDirectory "$($material.Texture).png"
    foreach ($tier in 1..9) {
        $overlayPath = Join-Path $layerTextureDirectory "layer_$tier.png"
        $compositePath = Join-Path $layerTextureDirectory "composite_$($material.Id)_$tier.png"
        New-CompositeTexture -BasePath $basePath -OverlayPath $overlayPath -OutputPath $compositePath
    }
}

$blocksJson = [ordered]@{ format_version = $formatVersion }
$zhLines = New-Object System.Collections.Generic.List[string]
$enLines = New-Object System.Collections.Generic.List[string]
$zhLines.Add("itemCategory.name.compressium=压缩块")
$enLines.Add("itemCategory.name.compressium=Compression Blocks")

foreach ($material in $materials) {
    foreach ($tier in 1..9) {
        $blockId = "compressium_$($material.Id)_$tier"
        $identifier = "$namespace`:$blockId"
        $textureKey = "ci_$($material.Id)_$tier"
        $baseTextureKey = "ci_base_$($material.Id)"
        $layerTextureKey = "ci_layer_$tier"
        $lootPath = "loot_tables/blocks/$blockId.json"
        $terrainTexture.texture_data[$textureKey] = [ordered]@{ textures = "textures/blocks/compressium/composite_$($material.Id)_$tier" }
        $blocksJson[$identifier] = [ordered]@{ sound = $material.Sound }

        $description = [ordered]@{
            identifier = $identifier
            category = "compressium"
        }
        $blockDefinition = [ordered]@{
            format_version = $formatVersion
            "minecraft:block" = [ordered]@{
                description = $description
                components = [ordered]@{
                    "minecraft:geometry" = "geometry.full_block"
                    "minecraft:material_instances" = [ordered]@{
                        "base" = [ordered]@{ texture = $textureKey; render_method = "opaque" }
                    }
                    "minecraft:destructible_by_mining" = [ordered]@{ seconds_to_destroy = 1.5 }
                    "minecraft:destructible_by_explosion" = [ordered]@{ explosion_resistance = 6.0 }
                    "minecraft:friction" = 0.6
                    "minecraft:loot" = $lootPath
                }
            }
        }
        Write-JsonFile -Path (Join-Path $behaviorPack "blocks\$blockId.json") -Value $blockDefinition

        $lootTable = [ordered]@{
            pools = @([ordered]@{
                rolls = 1
                entries = @([ordered]@{ type = "item"; name = $identifier; weight = 1 })
            })
        }
        Write-JsonFile -Path (Join-Path $behaviorPack "loot_tables\blocks\$blockId.json") -Value $lootTable

        $zhName = "$($material.Zh)压缩块 $tier 级"
        $enName = "$($material.En) Compressed Tier $tier"
        $zhLines.Add("tile.$identifier.name=$zhName")
        $zhLines.Add("item.$identifier=$zhName")
        $enLines.Add("tile.$identifier.name=$enName")
        $enLines.Add("item.$identifier=$enName")

        $sourceItem = if ($tier -eq 1) { $material.Base } else { "$namespace`:compressium_$($material.Id)_$($tier - 1)" }
        $compressRecipe = [ordered]@{
            format_version = $formatVersion
            "minecraft:recipe_shaped" = [ordered]@{
                description = [ordered]@{ identifier = "$namespace`:compress_$($material.Id)_$tier" }
                tags = @("crafting_table")
                group = "compressium_$($material.Category)_$($material.Id)"
                unlock = @([ordered]@{ item = $sourceItem })
                pattern = @("###", "###", "###")
                key = [ordered]@{ "#" = [ordered]@{ item = $sourceItem } }
                result = [ordered]@{ item = $identifier; count = 1 }
            }
        }
        Write-JsonFile -Path (Join-Path $behaviorPack "recipes\compress_$($material.Id)_$tier.json") -Value $compressRecipe

        $uncompressResult = if ($tier -eq 1) { $material.Base } else { "$namespace`:compressium_$($material.Id)_$($tier - 1)" }
        $uncompressRecipe = [ordered]@{
            format_version = $formatVersion
            "minecraft:recipe_shapeless" = [ordered]@{
                description = [ordered]@{ identifier = "$namespace`:uncompress_$($material.Id)_$tier" }
                tags = @("crafting_table")
                group = "compressium_$($material.Category)_$($material.Id)"
                unlock = @([ordered]@{ item = $identifier })
                ingredients = @([ordered]@{ item = $identifier })
                result = [ordered]@{ item = $uncompressResult; count = 9 }
            }
        }
        Write-JsonFile -Path (Join-Path $behaviorPack "recipes\uncompress_$($material.Id)_$tier.json") -Value $uncompressRecipe
    }
}

foreach ($category in $categoryOrder) {
    $categoryId = "compressium_$category"
    $categoryItems = @($materials | Where-Object { $_.Category -eq $category } | ForEach-Object {
        foreach ($tier in 1..9) { "$namespace`:compressium_$($_.Id)_$tier" }
    })
    $icon = $categoryItems[0]
    $groupName = "itemGroup.name.$categoryId"
    $zhLines.Add("itemCategory.name.$categoryId=$($categoryLabels[$category].Zh)")
    $enLines.Add("itemCategory.name.$categoryId=$($categoryLabels[$category].En)")
    $zhLines.Add("$groupName=$($categoryLabels[$category].Zh)压缩块")
    $enLines.Add("$groupName=$($categoryLabels[$category].En) Compression Blocks")
}

Write-JsonFile -Path (Join-Path $resourcePack "textures\terrain_texture.json") -Value $terrainTexture
Write-JsonFile -Path (Join-Path $resourcePack "blocks.json") -Value $blocksJson

# NetEase item layers are resolved through item_texture.json. These are
# separate UI badges; the base item/block texture remains unchanged.
$itemTexture = [ordered]@{
    resource_pack_name = "compressium_style"
    texture_name = "atlas.items"
    texture_data = [ordered]@{}
}
foreach ($tier in 1..9) {
    $itemTexture.texture_data["$namespace`:compressium_badge_$tier"] = [ordered]@{
        textures = "textures/ui/compressium/badge_$tier"
    }
}
Write-JsonFile -Path (Join-Path $resourcePack "textures\item_texture.json") -Value $itemTexture

# NetEase Mod Python entry point for inventory-only item overlays.
$scriptDirectory = Join-Path $behaviorPack "compressiumScripts"
New-Item -ItemType Directory -Force -Path $scriptDirectory | Out-Null
Write-TextFile -Path (Join-Path $scriptDirectory "__init__.py") -Content "# -*- coding: utf-8 -*-`n"
$modMain = @"
# -*- coding: utf-8 -*-

from mod.common.mod import Mod
import mod.server.extraServerApi as serverApi


@Mod.Binding(name="CompressiumInventoryBadge", version="1.0.9")
class CompressiumInventoryBadgeMod(object):

    @Mod.InitServer()
    def server_init(self):
        serverApi.RegisterSystem(
            "CompressiumInventoryBadge",
            "CompressiumInventoryBadgeServer",
            "compressiumScripts.server.CompressiumInventoryBadgeServerSystem"
        )

    @Mod.DestroyServer()
    def server_destroy(self):
        pass
"@
Write-TextFile -Path (Join-Path $scriptDirectory "modMain.py") -Content $modMain

$serverScript = @"
# -*- coding: utf-8 -*-

import mod.server.extraServerApi as serverApi


ServerSystem = serverApi.GetServerSystemCls()
NAMESPACE = "$namespace"
BADGE_BY_TIER = dict((tier, NAMESPACE + ":compressium_badge_" + str(tier)) for tier in range(1, 10))
ITEM_PREFIX = NAMESPACE + ":compressium_"


class CompressiumInventoryBadgeServerSystem(ServerSystem):

    def __init__(self, namespace, system_name):
        ServerSystem.__init__(self, namespace, system_name)
        self._level_id = serverApi.GetLevelId()
        self._item_factory = serverApi.GetEngineCompFactory()
        self._game = self._item_factory.CreateGame(self._level_id)
        self._refreshing = set()
        engine_namespace = serverApi.GetEngineNamespace()
        engine_system = serverApi.GetEngineSystemName()
        self.ListenForEvent(
            engine_namespace, engine_system,
            "PlayerInventoryOpenScriptServerEvent", self,
            self._on_inventory_open
        )
        self.ListenForEvent(
            engine_namespace, engine_system,
            "InventoryItemChangedServerEvent", self,
            self._on_inventory_changed
        )

    def Destroy(self):
        self.UnListenAllEvents()

    def _on_inventory_open(self, args):
        player_id = args.get("playerId")
        if player_id:
            self._game.AddTimer(0.05, self._refresh_player_inventory, player_id)

    def _on_inventory_changed(self, args):
        player_id = args.get("playerId")
        if not player_id:
            return
        self._game.AddTimer(0.05, self._refresh_player_inventory, player_id)

    def _refresh_player_inventory(self, player_id):
        if player_id in self._refreshing:
            return
        self._refreshing.add(player_id)
        try:
            item_component = self._item_factory.CreateItem(player_id)
            item_pos = serverApi.GetMinecraftEnum().ItemPosType
            items = {}
            for slot in range(36):
                item = item_component.GetPlayerItem(item_pos.INVENTORY, slot, True)
                if item:
                    updated = self._with_badge(item, item_component)
                    if updated is not None:
                        items[(item_pos.INVENTORY, slot)] = updated
            if items:
                item_component.SetPlayerAllItems(items)
        finally:
            self._refreshing.discard(player_id)

    def _with_badge(self, item, item_component):
        item_name = item.get("itemName", "")
        if not item_name.startswith(ITEM_PREFIX):
            return None
        try:
            tier = int(item_name.rsplit("_", 1)[1])
        except (TypeError, ValueError):
            return None
        if tier not in BADGE_BY_TIER:
            return None
        badge = BADGE_BY_TIER[tier]
        if item_component.GetItemLayer(item, 1) == badge:
            return None
        if item_component.SetItemLayer(item, 1, badge):
            return item
        return None
"@
Write-TextFile -Path (Join-Path $scriptDirectory "server.py") -Content $serverScript

Write-JsonFile -Path (Join-Path $resourcePack "texts\languages.json") -Value @("en_US", "zh_CN")
Write-TextFile -Path (Join-Path $resourcePack "texts\zh_CN.lang") -Content (($zhLines -join "`n") + "`n")
Write-TextFile -Path (Join-Path $resourcePack "texts\en_US.lang") -Content (($enLines -join "`n") + "`n")

Add-Type -AssemblyName System.Drawing
$iconPath = Join-Path $resourcePack "textures\ui\compressium_tab.png"
$icon = New-Object System.Drawing.Bitmap(16, 16)
try {
    for ($y = 0; $y -lt 16; $y++) {
        for ($x = 0; $x -lt 16; $x++) {
            $color = if ($x -eq 0 -or $y -eq 0 -or $x -eq 15 -or $y -eq 15) {
                [System.Drawing.Color]::FromArgb(255, 20, 20, 20)
            } elseif ((($x - 2) % 5 -eq 0) -or (($y - 2) % 5 -eq 0)) {
                [System.Drawing.Color]::FromArgb(255, 185, 185, 185)
            } else {
                [System.Drawing.Color]::FromArgb(255, 70, 70, 70)
            }
            $icon.SetPixel($x, $y, $color)
        }
    }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $iconPath) | Out-Null
    $icon.Save($iconPath, [System.Drawing.Imaging.ImageFormat]::Png)
} finally {
    $icon.Dispose()
}

$categoryConfig = [ordered]@{
    category = @([ordered]@{
        name = "compressium"
        labelText = "itemCategory.name.compressium"
        icon = "textures/ui/compressium_tab"
        sort_by_identifier = $false
    })
}
Write-JsonFile -Path (Join-Path $behaviorPack "netease_tab\category_config.json") -Value $categoryConfig

$groups = New-Object System.Collections.Generic.List[object]
foreach ($category in $categoryOrder) {
    $categoryItems = @($materials | Where-Object { $_.Category -eq $category } | ForEach-Object {
        foreach ($tier in 1..9) { "$namespace`:compressium_$($_.Id)_$tier" }
    })
    $groups.Add([ordered]@{
        group_name = "itemGroup.name.compressium_$category"
        icon = $categoryItems[0]
        list = $categoryItems
    })
}
Write-JsonFile -Path (Join-Path $behaviorPack "netease_group\group_config.json") -Value ([ordered]@{ groups = $groups.ToArray() })

$readme = @"
# Compressium Style 网易附加包

这是基于 Compressium 公开功能说明的独立 Bedrock/网易附加包实现，不包含原模组 Java 源码；资源包中包含 1 到 9 级覆盖层纹理，用于本地迁移测试。当前覆盖层为项目内重绘版本；如公开发布，请确认相关素材的再分发授权。

- 支持材料（20 种）：$materialNamesZh
- 每种材料支持 1-9 级压缩块
- 3x3 压缩配方；单个压缩块可反向解压为 9 个上一级材料
- 网易自定义 `Compressium` 标签页
- 石材、土质、矿物、下界、末地五个分类分组，用于物品栏中的按类折叠/展开
- 模组代码审核请提交 `dist/CompressiumStyle_CodeReview.zip`（根目录仅含 `behavior_pack/` 与 `resource_pack/`）；`.mcaddon` 仅用于游戏导入
- 为兼容网易客户端世界渲染，底图与 `layer_1.png` 到 `layer_9.png` 已预合成为不透明方块纹理；这些是方块外观，不是背包角标
- 网易物品栏等级角标使用独立的 textures/ui/compressium/badge_1.png 到 badge_9.png，通过 `SetItemLayer` 叠加到物品图标，不修改方块底图
- 角标只写入玩家 `INVENTORY` 槽位；不会主动写入 `CARRIED` 或 `OFFHAND`，手持三维模型、掉落物和世界放置方块不使用该角标层
- 角标脚本监听 `PlayerInventoryOpenScriptServerEvent` 与 `InventoryItemChangedServerEvent`，按 `compressium_<材料>_<等级>` 自动匹配 1-9 级图层

目标版本：MC Studio 1.1.48 / 游戏资源格式 1.21.40；当前附加包版本：1.0.9。
"@
Write-TextFile -Path (Join-Path $repoRoot "COMPRESSIUM_MIGRATION.md") -Content $readme

Write-Output "Generated 180 blocks, 360 recipes, 180 loot tables, 5 categories, 5 grouped tab sections, item layers, and NetEase server scripts."
