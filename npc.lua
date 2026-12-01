
require("dialogue")

npc = {}

local SHOP_MAP = "assets/maps/shopmap.lua"

local colors = {
    background = {0.13, 0.10, 0.19},
    inner = {0.20, 0.15, 0.28},
    border = {0.61, 0.46, 0.75},
    accent = {0.81, 0.67, 0.94},
    white = {0.97, 0.94, 1},
    muted = {0.74, 0.67, 0.81}
}

local function setColor(c, alpha)
    love.graphics.setColor(
        c[1], c[2], c[3], alpha or 1
    )
end

local function inShop()
    return map and map.current == SHOP_MAP
end


-- Resetira samo razgovora.
-- Ne promenq tutorialFinished.
function npc.resetDialogue()

    npc.interacted = false
    npc.dialogueStep = 1
    npc.currentLine = 1
    npc.playerLine = 1

    npc.currentspeaker =
        dialogues.introOrder[1] or "npc"

end


-- Premahva fizicheskata koliziq
function npc.removeCollider()

    if npc.collider then
        npc.collider:destroy()
        npc.collider = nil
    end

    npc.colliderWorld = nil

end


-- Suzdava solid collision za NPC-to
function npc.createCollider()

    if npc.collider or not world then
        return
    end

    npc.collider = world:newRectangleCollider(
        npc.x - 23,
        npc.y - 20,
        46,
        26
    )

    npc.collider:setType("static")
    npc.colliderWorld = world

end


function npc.load()

    npc.name = "Old Merchant"

    -- Poziciqta e pri krakata
    npc.x = 350
    npc.y = 240

    npc.interactionDistance = 105

    -- Razmer na geroq
    npc.worldHeight = 110

    npc.time = 0

    npc.canIinteract = false
    npc.tutorialFinished = false

    npc.collider = nil
    npc.colliderWorld = nil

    -- Fontove
    npc.NameFont = love.graphics.newFont(29)
    npc.DialogueFont = love.graphics.newFont(25)
    npc.interactFont = love.graphics.newFont(18)
    npc.smallFont = love.graphics.newFont(16)

    -- Sprite
    npc.sprite = love.graphics.newImage(
        "assets/oldmerchant.png"
    )

    npc.sprite:setFilter("nearest", "nearest")

    local sw, sh = npc.sprite:getDimensions()

    npc.worldScale = npc.worldHeight / sh

    -- Portrait crop
    local cropSize = math.min(
        sw * 0.68,
        sh * 0.46
    )

    local cropX = (sw - cropSize) / 2
    local cropY = sh * 0.025

    npc.portraitSize = cropSize

    npc.portraitQuad = love.graphics.newQuad(
        cropX,
        cropY,
        cropSize,
        cropSize,
        sw,
        sh
    )

    npc.resetDialogue()

end


function npc.update(dt)

    npc.time = npc.time + (dt or 0)

    -- Ako sme izvun magazina
    -- ili tutorial-ut e prikluchil
    if not inShop() or npc.tutorialFinished then

        npc.canIinteract = false
        npc.removeCollider()

        if npc.interacted then
            npc.resetDialogue()
        end

        return
    end

    -- NPC-to e solid
    npc.createCollider()

    if not player or not player.collider then

        npc.canIinteract = false
        npc.resetDialogue()

        return
    end

    local px, py = player.collider:getPosition()

    local dx = px - npc.x
    local dy = py - (npc.y - 20)

    local distance = math.sqrt(
        dx * dx + dy * dy
    )

    npc.canIinteract =
        distance <= npc.interactionDistance

    -- VAJNO:
    -- Zatvarq razgovora pri oddalechavane
    if not npc.canIinteract then
        npc.resetDialogue()
    end

end


-- Sinhronizira replikite
local function syncDialogueLine()

    npc.currentspeaker =
        dialogues.introOrder[npc.dialogueStep] or "npc"

    npc.currentLine = 0
    npc.playerLine = 0

    for i = 1, npc.dialogueStep do

        if dialogues.introOrder[i] == "player" then

            npc.playerLine =
                npc.playerLine + 1

        else

            npc.currentLine =
                npc.currentLine + 1

        end
    end
end


function npc.interact()

    -- Ne moje da govori sled tutorial-a
    if not inShop() or npc.tutorialFinished then
        return false
    end

    if not npc.canIinteract then

        if npc.interacted then
            npc.resetDialogue()
        end

        return false
    end

    -- Zapochva razgovora
    if not npc.interacted then

        npc.resetDialogue()
        npc.interacted = true

        syncDialogueLine()

        return true
    end

    -- Posledna replika: tutorial complete
    if npc.dialogueStep >= #dialogues.introOrder then

        npc.tutorialFinished = true
        npc.canIinteract = false

        npc.resetDialogue()
        npc.removeCollider()

        return true
    end

    -- Sledvashta replika
    npc.dialogueStep =
        npc.dialogueStep + 1

    syncDialogueLine()

    return true

end


function npc.draw()

    if not inShop()
        or npc.tutorialFinished
        or not npc.sprite then

        return
    end

    love.graphics.push("all")

    local sw, sh = npc.sprite:getDimensions()

    local scale = npc.worldScale
    local drawWidth = sw * scale
    local drawHeight = sh * scale

    local bob =
        math.sin(npc.time * 2) * 1.0

    -- Sqnka pod NPC-to
    love.graphics.setColor(0, 0, 0, 0.24)

    love.graphics.ellipse(
        "fill",
        npc.x,
        npc.y - 3,
        26,
        7
    )

    -- Sprite
    setColor(colors.white)

    love.graphics.draw(
        npc.sprite,
        npc.x - drawWidth / 2,
        npc.y - drawHeight + bob,
        0,
        scale,
        scale
    )

    -- Ime
    love.graphics.setFont(npc.interactFont)

    love.graphics.setColor(
        0.16, 0.10, 0.24, 0.85
    )

    love.graphics.rectangle(
        "fill",
        npc.x - 85,
        npc.y - drawHeight - 33,
        170,
        26,
        7,
        7
    )

    setColor(colors.white)

    love.graphics.printf(
        npc.name,
        npc.x - 85,
        npc.y - drawHeight - 30,
        170,
        "center"
    )

    -- Interaction prompt
    if npc.canIinteract and not npc.interacted then

        setColor(colors.accent)

        love.graphics.printf(
            "[E] Talk",
            npc.x - 80,
            npc.y - drawHeight - 59,
            160,
            "center"
        )
    end

    love.graphics.pop()

end


function npc.drawDialogue()

    if not npc.interacted
        or npc.tutorialFinished
        or not inShop() then

        return
    end

    love.graphics.push("all")

    local screenW, screenH =
        love.graphics.getDimensions()

    local w = math.min(1540, screenW - 80)
    local h = 235

    local x = (screenW - w) / 2
    local y = screenH - h - 42

    -- Potumnqvane na fona
    love.graphics.setColor(0, 0, 0, 0.20)

    love.graphics.rectangle(
        "fill",
        0, 0,
        screenW, screenH
    )

    -- Shadow
    love.graphics.setColor(0, 0, 0, 0.45)

    love.graphics.rectangle(
        "fill",
        x + 8,
        y + 10,
        w, h,
        16, 16
    )

    -- Background
    setColor(colors.background)

    love.graphics.rectangle(
        "fill",
        x, y,
        w, h,
        16, 16
    )

    -- Inner background
    setColor(colors.inner)

    love.graphics.rectangle(
        "fill",
        x + 9,
        y + 9,
        w - 18,
        h - 18,
        12, 12
    )

    -- Border
    setColor(colors.border)
    love.graphics.setLineWidth(3)

    love.graphics.rectangle(
        "line",
        x, y,
        w, h,
        16, 16
    )

    -- Accent line
    setColor(colors.accent)

    love.graphics.rectangle(
        "fill",
        x + 26,
        y + 10,
        w - 52,
        4,
        2, 2
    )

    -- Koi govori
    local speaker = npc.name

    local dialogueText =
        dialogues.npc1[npc.currentLine]

    if npc.currentspeaker == "player" then

        speaker = "You"

        dialogueText =
            dialogues.player[npc.playerLine]
    end

    dialogueText = dialogueText or "..."

    -- Name label
    setColor(colors.border)

    love.graphics.rectangle(
        "fill",
        x + 235,
        y - 22,
        270, 44,
        9, 9
    )

    setColor(colors.background)

    love.graphics.rectangle(
        "fill",
        x + 239,
        y - 18,
        262, 36,
        7, 7
    )

    love.graphics.setFont(npc.NameFont)
    setColor(colors.white)

    love.graphics.printf(
        speaker,
        x + 245,
        y - 16,
        250,
        "center"
    )

    -- Portrait
    local portraitX = x + 28
    local portraitY = y + 31
    local portraitSize = 172

    setColor(colors.border)

    love.graphics.rectangle(
        "fill",
        portraitX - 4,
        portraitY - 4,
        portraitSize + 8,
        portraitSize + 8,
        11, 11
    )

    love.graphics.setColor(0.32, 0.24, 0.42)

    love.graphics.rectangle(
        "fill",
        portraitX,
        portraitY,
        portraitSize,
        portraitSize,
        8, 8
    )

    -- Risuvame samo vutre v portreta
    love.graphics.setScissor(
        portraitX,
        portraitY,
        portraitSize,
        portraitSize
    )

    if npc.currentspeaker == "npc" then

        setColor(colors.white)

        local portraitScale =
            portraitSize / npc.portraitSize

        love.graphics.draw(
            npc.sprite,
            npc.portraitQuad,
            portraitX,
            portraitY,
            0,
            portraitScale,
            portraitScale
        )

    else

        love.graphics.setFont(npc.NameFont)
        setColor(colors.white)

        love.graphics.printf(
            "YOU",
            portraitX,
            portraitY + 68,
            portraitSize,
            "center"
        )
    end

    love.graphics.setScissor()

    -- Separator
    setColor(colors.border)

    love.graphics.line(
        x + 225,
        y + 35,
        x + 225,
        y + h - 29
    )

    -- Dialogue text
    love.graphics.setFont(npc.DialogueFont)
    setColor(colors.white)

    love.graphics.printf(
        dialogueText,
        x + 260,
        y + 65,
        w - 310,
        "left"
    )

    -- Tutorial progress
    love.graphics.setFont(npc.smallFont)
    setColor(colors.muted)

    love.graphics.print(
        "TUTORIAL  " ..
        npc.dialogueStep ..
        " / " ..
        #dialogues.introOrder,
        x + 260,
        y + h - 42
    )

    -- Continue / Finish
    local action = "[E] Continue"

    if npc.dialogueStep >= #dialogues.introOrder then
        action = "[E] Finish"
    end

    setColor(colors.accent)

    love.graphics.printf(
        action .. "    [ESC] Close",
        x + w - 420,
        y + h - 42,
        390,
        "right"
    )

    love.graphics.pop()

end
