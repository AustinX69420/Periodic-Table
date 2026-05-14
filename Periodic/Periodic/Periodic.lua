-- List of Joker files to load
local files = {
    "jokers/Hydrogen.lua",
    "jokers/Veritasium.lua",
    "jokers/Helium.lua",
    "jokers/Lithium.lua",
    "jokers/Beryllium.lua",
    "jokers/Boron.lua",
    "jokers/Carbon.lua",
    "jokers/Nitrogen.lua"
}

-- Load all Joker modules safely
for _, file in ipairs(files) do
    local status, joker_obj = pcall(function() return SMODS.load_file(file)() end)
    if not status then
        sendDebugMessage("Failed to load file: " .. file .. " - " .. tostring(joker_obj))
    end
end

-------------------------------------------------------------------------------
-- UI OVERRIDE: Glass Card Description
-------------------------------------------------------------------------------
local old_game_start = Game.start_game
function Game:start_game()
    old_game_start(self)

    -- Ensure the custom variable exists as soon as a run starts
    if G.GAME and not G.GAME.probabilities.glass_break_odds then
        G.GAME.probabilities.glass_break_odds = 4
    end

    if G.P_CENTERS and G.P_CENTERS.m_glass then
        local original_glass_loc_vars = G.P_CENTERS.m_glass.loc_vars
        G.P_CENTERS.m_glass.loc_vars = function(self, info_queue, card)
            local status, vars = pcall(original_glass_loc_vars, self, info_queue, card)
            if not status or not vars then vars = {vars = {4}} end

            if G.GAME and G.GAME.probabilities then
                local boron_denominator = G.GAME.probabilities.glass_break_odds or 4
                local normal_mod = G.GAME.probabilities.normal or 1
                vars.vars = vars.vars or {4}
                -- This updates the "1 in 4" text in the UI dynamically
                vars.vars[1] = boron_denominator / normal_mod
            end
            return vars
        end
    end
end

-------------------------------------------------------------------------------
-- Glass Enhancement Override (Native SMODS)
-------------------------------------------------------------------------------
SMODS.Enhancement:take_ownership('glass', {
    calculate = function(self, card, context)
        if context.remove_card and not context.blueprint then
            local odds = 4
            if G.GAME and G.GAME.probabilities and G.GAME.probabilities.glass_break_odds then
                odds = G.GAME.probabilities.glass_break_odds
            end

            -- Prevent division by zero or errors
            if odds < 1 then odds = 4 end

            -- Standard Balatro check: random roll < (normal_odds / denominator)
            if pseudorandom('glass') < (G.GAME.probabilities.normal or 1) / odds then
                return {
                    message = localize('k_shattered'),
                    shatter = true
                }
            end
            return {} -- Handled the check, card survived
        end
    end
})