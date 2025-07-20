local mod = RegisterMod("Completion-Marks Recap Screen", 1)
local game = Game()
local number_of_input = 0
local main_menu_render = 0
local tainted_storage = 0
local time_in_custom_menu = 0 -- Used for animation (Transaltion)
local time_in_tainted_menu = 0 -- Used for animation (Scale)

local debugLog = false
local is_using_gamepad = false

local in_chara_menu = false
local display_menu = false
local all_character_mode = false

local completion_base_scale = 0.9
local completion_all_scale = 0.6
local chara_base_scale = 0.5
local chara_all_scale = 0.3

local chara_count_base = 18
local chara_name = {"00_Random", "01_Isaac", "02_Magdalene", "03_Cain", "04_Judas", "06_Bluebaby", "05_Eve", "07_Samson", "08_Azazel", "09_Lazarus", "10_Eden", "11_TheLost", "12_Lilith", "13_Keeper", "15_Apollyon", "16_TheForgotten", "17_Bethany", "18_JacobEsau"}
local chara_type_id = {      -1,          0,              1,         2,          3,             4,        5,           6,           7,            8,         9,           10,          13,          14,            15,                16,           18,             19}
local chara_achievement_id = {-1,        -1,              1,         2,          3,            32,        42,         67,           79,          80,        81,           82,         199,         251,           340,               390,          404,            405}
--local chara_name_alt = {"00_Random", "01_Isaac", "02_Magdalene", "03_Cain", "04_Judas", "06_Bluebaby", "05_Eve", "07_Samson", "08_Azazel", "09_Lazarus", "10_Eden", "11_TheLost", "12_Lilith", "13_Keeper", "15_Apollyon", "16_TheForgotten", "17_Bethany", "18_JacobEsau"}
local chara_type_id_alt = {      -1,         21,             22,        23,         24,            25,       26,          27,          28,           29,        30,           31,          32,          33,            34,                35,           36,             37}
local chara_achievement_id_alt = {-1,       474,            475,       476,        477,           478,      479,        480,         481,         482,       483,          484,         485,         486,           487,               488,          489,            490}


local persistent_game_data
local COMPLETION_FILE_PATH = "gfx/ui/completion_widget.anm2"
local COMPLETION_OUTLINE_FILE_PATH = "gfx/ui/completion_widget_outline.anm2"
local COMPLETION_GOLD_FILE_PATH = "gfx/ui/completion_widget_gold.anm2"
local PORTRAIT_FILE_PATH = "gfx/ui/main menu/characterportraits.anm2"
local PORTRAIT_ALT_FILE_PATH = "gfx/ui/main menu/characterportraitsalt.anm2"
local BG_FILE_PATH = "gfx/ui/main menu/menuoverlay.anm2"
local BTN_MAIN_FILE_PATH = "gfx/ui/main menu/modpageswapwidget.anm2" -- Button used to show Input / Keyboard button is Layer 2 / Transform is ButtonIcon
local GAMEPAD_BTN_FILE_PATH = "gfx/ui/buttons.anm2"
local TITLE_FILE_PATH = "gfx/ui/ui_streak.anm2"

local MENU_SHOW_SOUND_ID = SoundEffect.SOUND_MENU_NOTE_APPEAR --"sfx/v2/menu_noteappear.wav"
local MENU_HIDE_SOUND_ID = SoundEffect.SOUND_MENU_NOTE_HIDE

--
-- Loading ressources and sprites
--

local sfxManager = SFXManager()

local font = Font() -- Used for main title
font:Load("font/upheavalmini.fnt")

local btn_main_sprite = Sprite()
btn_main_sprite:Load(BTN_MAIN_FILE_PATH, true)
btn_main_sprite:Play("Idle")

local completion_sprite = Sprite()
completion_sprite:Load(COMPLETION_FILE_PATH, true)
completion_sprite:Play("Idle")

local completion_outline_sprite = Sprite()
completion_outline_sprite:Load(COMPLETION_OUTLINE_FILE_PATH, true)
completion_outline_sprite:Play("Idle")

local completion_gold_sprite = Sprite()
completion_gold_sprite:Load(COMPLETION_GOLD_FILE_PATH, true)
completion_gold_sprite:Play("Idle")

local portrait_sprite = Sprite()
portrait_sprite:Load(PORTRAIT_FILE_PATH, true)

local portrait_alt_sprite = Sprite()
portrait_alt_sprite:Load(PORTRAIT_ALT_FILE_PATH, true)

local bg_sprite = Sprite()
bg_sprite:Load(BG_FILE_PATH, true)
bg_sprite:Play("Idle")

local controllerSprites = Sprite()
controllerSprites:Load(GAMEPAD_BTN_FILE_PATH, true)
controllerSprites:Play("XboxOne")
function mod:GetControllerSprite()
	return controllerSprites --(player and player.ControllerIndex > 0 and controllerSprites)
end

local titleSprite = Sprite()
titleSprite:Load(TITLE_FILE_PATH, true)

function mod:DisplayBossCompletionMarkElement(completion_counter, completion, bossEnum, bossID, pos)

    local boss = math.min(bossEnum , 2)
    if boss >= 2 then completion_counter = completion_counter + 1 end
    completion_sprite.SetFrame(completion_sprite, boss)
    completion_sprite.RenderLayer(completion_sprite, bossID, pos)
    return completion_counter
end

---@param playerType PlayerType
function mod:DisplayCompletionMarkElement(playerType, pos, paper_id, l_portrait_sprite, chara_name_array, chara_type_array, chara_achievement_array, selected)

    playerType = math.min(playerType, #chara_achievement_array)
    playerType = math.max(playerType, 1)
    local completion_scale = all_character_mode and completion_all_scale or completion_base_scale

    -- Unlocked character
    local achivement_id = chara_achievement_array[playerType]
    local has_Character = achivement_id < 0 or persistent_game_data.Unlocked(persistent_game_data, achivement_id)
    local anim_name = chara_name_array[playerType]

    if not has_Character then -- Do not unlocked the character

        if selected then

            completion_outline_sprite.Scale = Vector( completion_scale, completion_scale) * time_in_tainted_menu
            completion_outline_sprite.SetFrame(completion_outline_sprite, 2)
            completion_outline_sprite.Render(completion_outline_sprite, pos)

            --font:DrawString(string.sub(anim_name, 4), pos.X + 5, pos.Y + 40, KColor(0.215, 0.168, 0.176, 1))
        end

        --anim_name = chara_name_array[playerType]
        l_portrait_sprite:Play(anim_name)
        l_portrait_sprite:SetFrame(1)
        local sprite_offset = Vector( 28.5, 28) * completion_scale
        l_portrait_sprite.Render(l_portrait_sprite, pos + sprite_offset)
        
        return false
    end
    
    -- Completion-Mark Data
    local player_type_current_id = chara_type_array[playerType]
    local completion = Isaac.GetCompletionMarks(player_type_current_id)
    local completion_counter = 0
    local boss = 0

    completion_sprite.Scale = Vector( completion_scale, completion_scale) * time_in_tainted_menu
    
    -- Outline
    if selected then
        completion_outline_sprite.Scale = completion_sprite.Scale
        completion_outline_sprite.Render(completion_outline_sprite, pos)
        completion_outline_sprite.SetFrame(completion_outline_sprite, math.min(completion.Delirium , 1))
    end

    -- Paper
    boss = math.min(completion.Delirium , 2)
    if boss >= 2 then completion_counter = completion_counter + 1 end
    completion_sprite.SetFrame(completion_sprite, paper_id + boss)
    completion_sprite.RenderLayer(completion_sprite, 0, pos)

    -- Bosses
    completion_counter = mod:DisplayBossCompletionMarkElement(completion_counter, completion, completion.MomsHeart, 1, pos)
    completion_counter = mod:DisplayBossCompletionMarkElement(completion_counter, completion, completion.Isaac, 2, pos)
    completion_counter = mod:DisplayBossCompletionMarkElement(completion_counter, completion, completion.Satan, 3, pos)
    completion_counter = mod:DisplayBossCompletionMarkElement(completion_counter, completion, completion.BossRush, 4, pos)
    completion_counter = mod:DisplayBossCompletionMarkElement(completion_counter, completion, completion.BlueBaby, 5, pos)
    completion_counter = mod:DisplayBossCompletionMarkElement(completion_counter, completion, completion.Lamb, 6, pos)
    completion_counter = mod:DisplayBossCompletionMarkElement(completion_counter, completion, completion.MegaSatan, 7, pos)
    completion_counter = mod:DisplayBossCompletionMarkElement(completion_counter, completion, completion.Hush, 9, pos)
    completion_counter = mod:DisplayBossCompletionMarkElement(completion_counter, completion, completion.Mother, 10, pos)
    completion_counter = mod:DisplayBossCompletionMarkElement(completion_counter, completion, completion.Beast, 11, pos)

    -- Greed
    mod:DisplayBossCompletionMarkElement(0, completion, completion.UltraGreed, 8, pos)
    completion_counter = mod:DisplayBossCompletionMarkElement(completion_counter, completion, completion.UltraGreedier, 8, pos)

    if completion_counter >= 11 then
        completion_gold_sprite.Scale = completion_sprite.Scale
        completion_gold_sprite.Render(completion_gold_sprite, pos)
    end
    
    anim_name = chara_name_array[playerType]
    l_portrait_sprite:Play(anim_name)

    local chara_scale = all_character_mode and chara_all_scale or chara_base_scale
    l_portrait_sprite.Scale = Vector(chara_scale, chara_scale) * time_in_tainted_menu
    l_portrait_sprite.Render(l_portrait_sprite, pos + Vector( -5 , 20))
    
    --Isaac.RenderText(tostring(anim_name), pos.X - 7, pos.Y - 15, 1, 1, 1, 1)
    --Isaac.RenderText(tostring(completion_counter), pos.X - 7, pos.Y - 25, 1, 1, 1, 1)
    return true
end

---@param playerType PlayerType
function mod:DisplayCompletionMark(playerType, pos, tainted, selected)

    local chara_name_array = chara_name--tainted == 0 and chara_name or chara_name_alt
    local chara_type_array = tainted == 0 and chara_type_id or chara_type_id_alt
    local chara_achievement_array = tainted == 0 and chara_achievement_id or chara_achievement_id_alt
    local l_portrait_sprite = tainted == 0 and portrait_sprite or portrait_alt_sprite
    local paper_id = tainted == 0 and 0 or 5

    return mod:DisplayCompletionMarkElement(playerType, pos, paper_id, l_portrait_sprite, chara_name_array, chara_type_array, chara_achievement_array, selected)
end

function mod:HasUnlockedAnyTaintedCharacter()

    -- ID starts at 2 to match the playerType ID
    for i = 2, #chara_achievement_id_alt, 1 do
        local achivement_id = chara_achievement_id_alt[i]
        local has_character = achivement_id < 0 or persistent_game_data.Unlocked(persistent_game_data, achivement_id)

        if has_character then
            --print("Has chara: "..tostring(achivement_id))
            --count = count + 1
            return true
        end
    end

    -- Do not own any tainted
    return false
end

function mod:DisplayInputButton(btnPos, scale, frameToShow)

    local btnFinalPos = Isaac.WorldToMenuPosition(MainMenuType.CHARACTER, btnPos)
    btn_main_sprite.Scale = Vector(scale, scale)
    btn_main_sprite.SetFrame(btn_main_sprite, frameToShow)

    if is_using_gamepad then
        btn_main_sprite.RenderLayer(btn_main_sprite, 0, btnFinalPos)
        btn_main_sprite.RenderLayer(btn_main_sprite, 1, btnFinalPos)

        -- The controller Button
        local controllerSprite = mod:GetControllerSprite()
        local controllerBtnFinalPos = btnFinalPos + Vector(-11, -1) * btn_main_sprite.Scale
        controllerSprite.Scale = Vector(scale, scale) --completion_base_scale, completion_base_scale)
        if controllerSprite then
            -- LT = Frame 12 & RT = Frame 13
            local controllerBtn = frameToShow > 1 and 13 or 12
            controllerSprites.SetFrame(controllerSprites, controllerBtn)
            controllerSprites.Render(controllerSprites, controllerBtnFinalPos)
        else
            Isaac.RenderText("No ControllerSprite", 5, 30, 1, 1, 1, 1)
        end
        -- End - Controller button
    else

        -- The default Keyboard sprite
        btn_main_sprite.Render(btn_main_sprite, btnFinalPos)
    end 
end

-- For floats
function mod:Lerp(a, b, t)
	return a + (b - a) * t
end

---@param a Vector
---@param b Vector
function mod:LerpVector(a, b, t)
	return Vector( mod:Lerp(a.X, b.X, t), mod:Lerp(a.Y, b.Y, t))
end

function mod:MainMenuRender() -- Called every frame in the menu
    
    main_menu_render = 1
    mod:CheckMenuState()

    if in_chara_menu then
        local chara_id = CharacterMenu.GetSelectedCharacterID()
        local tainted = CharacterMenu.GetSelectedCharacterMenu()
        local base_tainted = tainted

        -- Called when siwtching between tainted & normal characters
        if tainted ~= tainted_storage then
            tainted_storage = tainted
            time_in_tainted_menu = 0
        end

        if debugLog then 
            Isaac.RenderText("Selected character = "..chara_id.." tainted "..tainted.." at difficulty "..diff, 5, 30, 1, 1, 1, 1)
            Isaac.RenderText("Gamepad: "..tostring(is_using_gamepad).." display menu: "..tostring(display_menu), 5, 60, 1, 1, 1, 1)
            Isaac.RenderText("Time: "..tostring(time_in_custom_menu).." frame_delta: "..tostring(Isaac:GetTime()), 5, 60, 1, 1, 1, 1)
            Isaac.RenderText(tostring(tainted_storage).." vs "..tostring(tainted), 5, 60, 1, 1, 1, 1)
        end
        
        -- For testing
        if Input.IsActionTriggered(ButtonAction.ACTION_MENULEFT, 0) then
            print("ACTION_MENULEFT is pressed - MainMenuRender()")
        end

        -- Input btn
        local btnPos = Vector( -5, 80)
        local frame_to_show = display_menu and 1 or 0
        mod:DisplayInputButton(btnPos, completion_base_scale, frame_to_show)

        -- Animation
        local anim_speed = 8
        local frame_delta = (1/60) * anim_speed
        if display_menu and time_in_custom_menu < 1.0 then -- Not in menu
            time_in_custom_menu = time_in_custom_menu + frame_delta
        elseif not display_menu and time_in_custom_menu > 0.0 then
            time_in_custom_menu = time_in_custom_menu - frame_delta
        end

        -- Tainted
        if time_in_tainted_menu < 1.0 then -- Not in menu
            time_in_tainted_menu = time_in_tainted_menu + frame_delta
        end
        -- END - Animation

        -- Display the menu
        if time_in_custom_menu > 0.0 then
            local posX = 0
            local posY = 0
            local column = 6
            local chara_count = chara_count_base
            local count = 0
            local lerp_value = math.min( 1, time_in_custom_menu)
            local screenWidth = Isaac.GetScreenWidth()
            local screenHeight = Isaac.GetScreenHeight()
            local baseOffset = Vector(-15, 25)
            local spacing = Vector(77, 70)
            local chara_index = 0
            local last_line = false
            local last_line_missing = 1
            
            -- Alternative mod
            if all_character_mode then
                chara_count = chara_count_base * 2 - 1
                column = 9
                spacing.Y = spacing.Y + 11 -- Quick fix to look more consistent
                spacing = spacing * 0.65
            end

            -- BG Sprite
            local bg_scale = Vector(1.25, 1.25)
            local bg_pos = Vector(-150, -75)
            bg_sprite.Color = Color( 1, 1, 1, lerp_value)
            bg_sprite.Scale = bg_scale
            bg_sprite.Render(bg_sprite, Isaac.WorldToMenuPosition(MainMenuType.CHARACTER, bg_pos * bg_scale) )

            local offsetYPos = 300

            for i = 2, chara_count, 1 do

                if all_character_mode and i == chara_count_base + 1 then
                    count = count + 1
                end


                chara_index = i
                local row_id = math.floor(count / column)
                posX = spacing.X * (count % column)
                posY = spacing.Y * row_id

                -- Mode difference
                if all_character_mode then
                    tainted = i > chara_count_base and 1 or 0

                    last_line = row_id == 1 or row_id == 3  -- 1 or 4 == Number of rows on the screen (w/ 17 characters)
                    last_line_missing = 1
                    if tainted > 0 then
                        chara_index = i - chara_count_base + 1
                    end
                else 
                    last_line = (row_id >= (chara_count / column - 1))  -- 2 == Number of rows on the screen (w/ 17 characters)
                    last_line_missing = 1
                end
                
                -- Last row
                if last_line then
                    posX = (spacing.X * (column / (column - last_line_missing))) * (count % column)
                end
                
                local center_pos = Vector(200, -20) -- Anim starts from the top
                
                posY = posY + (1 - math.min(lerp_value,1)) * offsetYPos
                local elem_pos = baseOffset + Vector(posX, posY)
                elem_pos = Isaac.WorldToMenuPosition(MainMenuType.CHARACTER, elem_pos)


                local selected = (chara_index == chara_id+1) and (base_tainted == tainted)
                local has_chara = mod:DisplayCompletionMark( chara_index, elem_pos, tainted, selected)
                
                count = count + 1

            end

            local txt_pos
            local txt_alti = 0
            txt_pos = Isaac.WorldToMenuPosition(MainMenuType.CHARACTER, Vector(200, txt_alti))
            if titleSprite.IsFinished(titleSprite) then 
                --titleSprite.SetFrame(titleSprite, 0)
                --titleSprite.Play(titleSprite, "TextIn", true)
            end
            titleSprite.Scale = Vector( 0.8, 0.8)
            titleSprite.Update(titleSprite)
            titleSprite.RenderLayer(titleSprite, 0, txt_pos)
            --titleSprite.Render(titleSprite, txt_pos)

            txt_pos = Isaac.WorldToMenuPosition(MainMenuType.CHARACTER, Vector(150, txt_alti - 3))
            local txt_scale = 1
            local txt_color = KColor(1, 1, 1, lerp_value)
            font:DrawStringScaled("Completion recap", txt_pos.X, txt_pos.Y, txt_scale, txt_scale, txt_color, 0, 1)
            if debugLog then 
                font:DrawStringScaled("Debug "..tostring(titleSprite.GetFrame(titleSprite).." "..tostring(titleSprite.IsFinished(titleSprite))), txt_pos.X, txt_pos.Y + 15, txt_scale, txt_scale, txt_color, 0, false)
            end

            -- Input Buttons
            local btnPos = Vector( -10, 240)
            local btnScale = 0.7
            btnPos.Y = btnPos.Y + (1 - math.min(lerp_value,1)) * offsetYPos
            mod:DisplayInputButton(btnPos, completion_base_scale * btnScale, 1)
            
            if mod:HasUnlockedAnyTaintedCharacter() then
                btnPos.X = btnPos.X + 50 * btnScale
                local frame_to_show = all_character_mode and 3 or 2
                mod:DisplayInputButton(btnPos, completion_base_scale * btnScale, frame_to_show)
            end
        end
    end

end

function mod:DisplayCustomMenu()

    sfxManager:Play(MENU_SHOW_SOUND_ID)
    persistent_game_data = Isaac.GetPersistentGameData()

    -- Set values for animation
    time_in_tainted_menu = 1
    time_in_custom_menu = 0

    -- Reset title anim
    titleSprite.SetFrame(titleSprite, 0)
    titleSprite.Play(titleSprite, "TextIn", true)
end

function mod:HideCustomMenu()

    sfxManager:Play(MENU_HIDE_SOUND_ID)

    -- Reset title anim
    titleSprite.SetFrame(titleSprite, 0)
    titleSprite.Play(titleSprite, "TextOut", true)
end

---@param controllerID integer
function mod:CheckControlType(controllerID)

    -- Button_Action Count = 26
    for i = 1, 26, 1 do
        if Input.IsActionTriggered(i, controllerID) then
            is_using_gamepad = controllerID > 0
            return
        end
    end

end

function mod:CheckMenuState()
    
    -- In main menu
    local menu_type = MenuManager.GetActiveMenu() -- Can only be used in main menu
    
    if(menu_type == MainMenuType.TITLE or menu_type == MainMenuType.SAVES) then
        return
    end

    if(menu_type == MainMenuType.CHARACTER) then

        --print("input_hook "..tostring(input_hook).." -> "..tostring(button_action)) -- Spam all the time button_action 16 and 17
        in_chara_menu = true
    
        -- Show custom menu
        -- If Pressing T or LT
        if Input.IsButtonTriggered(Keyboard.KEY_T, 0) or Input.IsActionTriggered(ButtonAction.ACTION_MENULT, 1) then

            number_of_input = 0 -- Add delay of 1 frame between input
            display_menu = not display_menu

            if debugLog then
                print("T is pressed with display_menu: "..tostring(display_menu))
            end


            if display_menu then
                -- Show menu
                mod:DisplayCustomMenu()
            else
                -- Hide menu
                mod:HideCustomMenu()
            end
        end

        -- If Pressing Y or RT
        if display_menu and (Input.IsButtonTriggered(Keyboard.KEY_Y, 0) or Input.IsActionTriggered(ButtonAction.ACTION_MENURT, 1)) then

            local hasTainted = mod:HasUnlockedAnyTaintedCharacter()

            if not hasTainted then
                return
            end

            number_of_input = 0 -- Add delay of 1 frame between input

            -- Switch mode to display all the characters at once
            all_character_mode = not all_character_mode
        end

        mod:CheckControlType(0)
        mod:CheckControlType(1)

    else
        display_menu = false
    end
end

--[[
function mod:MenuInputAction(entity, input_hook, button_action) -- Called every frame in the menu
    
    number_of_input = number_of_input + 1
    keyboard_btn_pressed = false

    if number_of_input <= 1 or main_menu_render <= 0 then
        return
    end

    -- Check if game is in main_menu
    local inGame = Isaac.IsInGame()
    local isPaused = game:IsPaused()
    local inPauseMenu = game:IsPauseMenuOpen()
    --print("Game is paused "..tostring(isPaused).." game in pause menu: "..tostring(inPauseMenu))

    if Isaac.GetPlayer() == not nil or inGame or inPauseMenu then
        return
    end

    mod:CheckMenuState()

end
]]

-- Callback
mod:AddCallback(ModCallbacks.MC_MAIN_MENU_RENDER, mod.MainMenuRender)
--mod:AddCallback(ModCallbacks.MC_MENU_INPUT_ACTION, mod.MenuInputAction)