local atlas = SMODS.Atlas {
    key = "Veritasium_Atlas",
    path = "Veritasium.png", 
    px = 71, 
    py = 95
}

local Veritasium_joker = SMODS.Joker {
    key = "Veritasium",
    config = { extra = { } }, 
    rarity = 4,
    pos = { x = 0, y = 0 },
    atlas = "Veritasium_Atlas",
    cost = 20,
    blueprint_compat = true,
    loc_txt = {
        name = 'Veritasium',
        text = {
            "Gives {C:mult}10^X",
            "where {X:attention,C:white}X{} is the number of",
            "{C:attention}Elemental{} Jokers held",
            "{C:inactive}(Currently: {C:mult}^#1#{C:inactive})",
        }
    },

    loc_vars = function(self, info_queue, card)
        local count = 0
        if G.jokers and G.jokers.cards then
            for _, j in ipairs(G.jokers.cards) do
                -- Using :lower() makes sure "Periodic" and "periodic" both work
                if j.config.center.key:lower():find("periodic") then
                    count = count + 1
                end
            end
        end
        return { vars = { count } }
    end,

    calculate = function(self, card, context)
        if context.joker_main then
            local count = 0
            for _, j in ipairs(G.jokers.cards) do
                if j.config.center.key:lower():find("periodic") then
                    count = count + 1
                end
            end

            if count > 1 then 
                -- Instead of Mult^Count, let's do a massive XMult
                -- This is much more stable for the game engine.
                -- For example: 10 ^ Count (5 elements = X100,000 Mult)
                local x_mult_val = 10 ^ (count - 1) 

                return {
                    message = "X" .. x_mult_val,
                    Xmult_mod = x_mult_val,
                    colour = G.C.MULT
                }
            end
        end
    end
}

return Veritasium_joker